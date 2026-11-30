require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with the factory defaults" do
    expect(build(:user)).to be_valid
  end

  it "requires a name" do
    user = build(:user, name: "")

    expect(user).not_to be_valid
    expect(user.errors[:name]).to be_present
  end

  it "requires a well-formed email address" do
    user = build(:user, email_address: "not-an-email")

    expect(user).not_to be_valid
    expect(user.errors[:email_address]).to be_present
  end

  it "normalizes the email address" do
    user = build(:user, email_address: "  Ana@Example.COM ")

    expect(user.email_address).to eq("ana@example.com")
  end

  it "rejects an email address already taken, ignoring case" do
    create(:user, email_address: "ana@example.com")
    user = build(:user, email_address: "ANA@example.com")

    expect(user).not_to be_valid
    expect(user.errors[:email_address]).to be_present
  end

  it "requires a password of at least 8 characters" do
    user = build(:user, password: "short")

    expect(user).not_to be_valid
    expect(user.errors[:password]).to be_present
  end
end
