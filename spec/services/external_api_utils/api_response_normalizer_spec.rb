# frozen_string_literal: true

# Diable the following since we need to test indifferent access
# rubocop:disable Lint/SymbolConversion
RSpec.describe ExternalApiUtils::ApiResponseNormalizer do
  subject(:described) { described_class.new }

  before do
    stub_const("ExampleResponse", Struct.new(:body, keyword_init: true))
  end

  describe "#normalize_api_response" do
    context "when the response is blank" do
      it "returns an empty hash" do
        expect(described.normalize_api_response(response: nil)).to(eq({}))
        expect(described.normalize_api_response(response: [])).to(eq({}))
        expect(described.normalize_api_response(response: {})).to(eq({}))
      end
    end

    context "when the response is an array" do
      it "normalizes any hashes contained in the response" do
        test_response = ExampleResponse.new(body: [{ "foo": 1 }, { bar: 2 }])

        result = described.normalize_api_response(response: test_response)
        expect(result.first[:foo]).to eq 1
        expect(result.last["bar"]).to eq 2
      end
    end

    context "when the response is a hash" do
      it "normalizes the hashes" do
        test_response = ExampleResponse.new(body: { "foo": { bar: 1, "baz": 2 } })

        result = described.normalize_api_response(response: test_response)
        expect(result[:foo]["bar"]).to eq 1
        expect(result[:foo][:baz]).to eq 2
      end
    end
  end
end
# rubocop:enable Lint/SymbolConversion
