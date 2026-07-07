class Demo2sController < ApplicationController
  before_action :set_demo2, only: %i[ show edit update destroy ]

  def index
    load_demo2s
  end

  def show
    render layout: false
  end

  def new
    @demo2 = Demo2.new
    render layout: false
  end

  def edit
    render layout: false
  end

  def create
    @demo2 = Demo2.new(demo2_params)

    if @demo2.save
      respond_to do |format|
        format.html { redirect_to demo2s_path(request.query_parameters), notice: "Demo2 was successfully created." }
        format.turbo_stream do
          load_demo2s
          flash.now[:notice] = "Demo2 was successfully created."
        end
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity, layout: false }
        format.turbo_stream { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @demo2.update(demo2_params)
      respond_to do |format|
        format.html { redirect_to demo2s_path(request.query_parameters), notice: "Demo2 was successfully updated." }
        format.turbo_stream do
          load_demo2s
          flash.now[:notice] = "Demo2 was successfully updated."
        end
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_entity, layout: false }
        format.turbo_stream { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @demo2.destroy!
    respond_to do |format|
      format.html { redirect_to demo2s_path(request.query_parameters), notice: "Demo2 was successfully deleted.", status: :see_other }
      format.turbo_stream do
        load_demo2s
        flash.now[:notice] = "Demo2 was successfully deleted."
      end
    end
  end

  private

    def set_demo2
      @demo2 = Demo2.find(params[:id])
    end

    def load_demo2s
      @q = Demo2.ransack(params[:q])
      @pagy, @demo2s = pagy(:offset, @q.result.order(created_at: :desc), **pagy_index_options(demo2s_path))
    end

    def demo2_params
      params.require(:demo2).permit(:title, :body, :active)
    end
end
