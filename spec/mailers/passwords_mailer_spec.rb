require "rails_helper"

RSpec.describe PasswordsMailer, type: :mailer do
  describe "#reset" do
    let(:user) { create(:user, email_address: "ana@example.com") }
    let(:mail) { described_class.reset(user) }

    it "is sent to the user with a Portuguese subject" do
      expect(mail.to).to eq([ "ana@example.com" ])
      expect(mail.subject).to eq("Redefina sua senha no Rumo")
    end

    it "contains the reset link and when it expires" do
      body = mail.text_part.body.to_s

      expect(body).to include("/passwords/")
      expect(body).to include("O link expira em 15 minutos")
    end
  end
end
