require 'rails_helper'

RSpec.describe QuotesController, type: :controller do
  fixtures :trip_types, :excesses, :covers, :destinations

  describe 'GET #new' do
    it 'returns successful response' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    let(:trip_type_id) { trip_types(:trip_type_return).id }
    let(:start_date) { Date.today }
    let(:end_date) { Date.today + 14.days }
    let(:excess_id) { excesses(:excesses_one_hundred).id }
    let(:cover_id) { covers(:covers_basic).id }
    let(:destination_ids) { [ destinations(:destinations_australia).id ] }
    let(:params) do
      {
        quote: {
          trip_type_id: trip_type_id,
          start_date: start_date,
          end_date: end_date,
          excess_id: excess_id,
          cover_id: cover_id,
          destination_ids: destination_ids,
          travellers_attributes: {
            "0" => { age: 30 }
          }
        }
      }
    end

    subject { post :create, params: params }

    context 'with valid params' do
      it 'creates a new quote' do
        subject
        expect(Quote.count).to eq(1)
        expect(Quote.last.cover_id).to eq(covers(:covers_basic).id)
      end

      it 'creates travellers' do
        subject
        expect(Quote.last.travellers.count).to eq(1)
      end

      it 'redirects to quote show page' do
        subject
        expect(response).to redirect_to(quote_path(Quote.last))
      end
    end

    context 'with invalid params' do
      let(:start_date) { Date.today }
      let(:end_date) { Date.today - 1.day }

      it 'does not create a quote' do
        subject
        expect(Quote.count).to eq(0)
      end

      it 'renders the new template' do
        subject
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'GET #show' do
    let(:quote) { create(:quote) }
    subject { get :show, params: { id: quote.id } }

    it 'returns a successful response' do
      subject
      expect(response).to be_successful
    end

    it 'assigns the requested quote' do
      subject
      expect(assigns(:quote)).to eq(quote)
    end

    it 'builds quote options for all covers' do
      subject
      expect(assigns(:quote_options).size).to eq(3)
    end
  end

  describe 'POST #calculate' do
    let(:quote) { create(:quote) }
    let(:cruise) { false }
    let(:snow) { false }
    let(:params) { { id: quote.id, cruise: cruise, snow: snow } }
    subject { post :calculate, params: params, format: :json }

    context 'when no addons added' do
      it 'returns pricing for all three covers' do
        subject
        res = JSON.parse(response.body)
        # binding.pry
        # res = {"basic"=>{"base_premium"=>1.65, "cruise_addon"=>0.0, "snow_addon"=>0.0, "total"=>1.65},
        #  "plus"=>{"base_premium"=>2.4, "cruise_addon"=>0.0, "snow_addon"=>0.0, "total"=>2.4},
        #  "elite"=>{"base_premium"=>2.56, "cruise_addon"=>0.0, "snow_addon"=>0.0, "total"=>2.56}}
        expect(res).to have_key('basic')
        expect(res).to have_key('plus')
        expect(res).to have_key('elite')
        expect(res["basic"]["cruise_addon"]).to eq(0.0)
        expect(res["basic"]["snow_addon"]).to eq(0.0)
      end
    end

    context 'when cruise addon is selected' do
      let(:cruise) { true }

      it 'includes cruise_addon' do
        subject
        res = JSON.parse(response.body)

        expect(res["basic"]["cruise_addon"]).to be > 0
      end
    end

    context 'when cruise addon is selected' do
      let(:snow) { true }
      let(:params) do
        {
          id: quote.id,
          cruise: cruise,
          snow: snow,
          snow_start_date: quote.start_date + 1.day,
          snow_end_date: quote.start_date + 5.days
        }
      end

      it 'includes cruise_addon' do
        subject
        res = JSON.parse(response.body)

        expect(res["elite"]["snow_addon"]).to be > 0
      end
    end

    context 'when cruise & snow addons are selected' do
      let(:cruise) { true }
      let(:snow) { true }
      let(:params) do
        {
          id: quote.id,
          cruise: cruise,
          snow: snow,
          snow_start_date: quote.start_date + 1.day,
          snow_end_date: quote.start_date + 5.days
        }
      end

      it 'includes cruise_addon & snow_addon' do
        subject
        res = JSON.parse(response.body)

        expect(res["plus"]["cruise_addon"]).to be > 0
        expect(res["elite"]["snow_addon"]).to be > 0
      end
    end
  end
end
