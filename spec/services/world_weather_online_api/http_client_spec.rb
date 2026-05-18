# frozen_string_literal: true

RSpec.describe WorldWeatherOnlineApi::HttpClient do
  subject(:described) { described_class.new }

  let(:mock_faraday) { instance_double(Faraday::Connection) }
  let(:response_body) { { foo: "bar" }.with_indifferent_access }
  let(:mock_response) { instance_double(Faraday::Response, body: response_body, success?: true) }

  before do
    allow(Faraday).to receive(:new).and_return(mock_faraday)
  end

  describe "#do_api_request" do
    it "sends an HTTP request using Faraday" do
      expect(mock_faraday).to receive(:get)
        .with("/api/v1/test", any_args)
        .and_return(mock_response)

      result = described.do_api_request(endpoint: "/api/v1/test", method: :get)

      expect(result[:foo]).to eq "bar"
      expect(result["foo"]).to eq "bar"
    end

    context "when a Faraday::Error is raised" do
      it "raises the exception" do
        expect(mock_faraday).to receive(:get)
          .with("/api/v1/test", any_args)
          .and_raise(Faraday::Error)

        expect do
          described.do_api_request(endpoint: "/api/v1/test", method: :get)
        end.to raise_error(Faraday::Error)
      end
    end

    context "when a Faraday::TooManyRequestsError is raised" do
      it "retries until the number of retries are exhausted" do
        expect(mock_faraday).to receive(:get)
          .exactly(4).times
          .with("/api/v1/test", any_args)
          .and_invoke(
            proc { fail Faraday::TooManyRequestsError },
          )

        expect do
          described.do_api_request(endpoint: "/api/v1/test", method: :get)
        end.to raise_error(Faraday::TooManyRequestsError)
      end
    end
  end
end
