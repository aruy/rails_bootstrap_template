# Rails Bootstrap CRUD Template

このリポジトリは、RailsでBootstrapベースのCRUD画面を作るためのひな形です。

目的は「新しいRailsアプリで毎回同じように作る一覧、参照、編集、削除、モーダル、toast、Pagy改ページ、Turbo Stream部分更新」を、最初から見本つきで置いておくことです。

実働確認用として、次の3パターンを用意しています。

- `/demo1`: 一覧、参照画面、編集画面、削除
- `/demo2`: 一覧、参照モーダル、編集モーダル、削除
- `/demo3`: 一覧、一覧上で編集、削除

CSSはBootstrap、アイコンはFont Awesome、JavaScriptとCSSは`app/javascript`配下からesbuildでbundleします。

## 起動

初回またはDBを作り直した時:

```sh
bin/rails db:migrate
bin/rails db:seed
```

開発サーバ:

```sh
bin/dev
```

確認URL:

```text
http://127.0.0.1:3000/demo1
http://127.0.0.1:3000/demo2
http://127.0.0.1:3000/demo3
```

JS/CSSの単発build:

```sh
yarn build
```

Rails側のautoload確認:

```sh
bin/rails zeitwerk:check
```

## 使っている主な技術

- Rails 8.1
- Slim
- Turbo Rails
- Stimulus
- Bootstrap 5
- Font Awesome
- Pagy
- esbuild

## CRUDパターン生成

このリポジトリには`crud_pattern` generatorがあります。

通常ページ型:

```sh
bin/rails generate crud_pattern Post title:string body:text active:boolean --pattern=page
```

モーダル型:

```sh
bin/rails generate crud_pattern Post title:string body:text active:boolean --pattern=modal
```

一覧上編集型:

```sh
bin/rails generate crud_pattern Post title:string body:text active:boolean --pattern=inline
```

生成されるもの:

- model
- migration
- controller
- route
- index view
- list partial
- form partial、必要なパターンのみ
- show/new/edit view、必要なパターンのみ
- `create.turbo_stream.slim`
- `update.turbo_stream.slim`
- `destroy.turbo_stream.slim`
- モーダル型のみ`new.turbo_stream.slim`と`edit.turbo_stream.slim`

## 全体構造

### `Gemfile`

Ruby gemの依存関係を定義します。

このテンプレートで重要なgem:

- `rails`: Rails本体
- `slim` / `slim-rails`: viewをSlimで書くため
- `pagy`: 一覧の改ページ
- `ransack`: 一覧の検索
- `bootstrap_form`: Bootstrap向けフォーム補助。現状demoでは標準`form_with`中心
- `active_link_to`: activeなリンク生成に使える。現状Navbarは素の`link_to`
- `requestjs-rails`: 必要に応じてTurbo/JS連携に使える
- `dotenv-rails`: `.env`利用向け
- `letter_opener_web`: 開発環境でメール確認向け

このテンプレートのCRUDは、Rails標準の`form_with`、Turbo、Stimulusを中心に動きます。

### `package.json`

JavaScriptとCSSのnpm依存を管理します。

重要な依存:

- `bootstrap`: Bootstrap CSSとJS
- `@popperjs/core`: Bootstrap dropdown/modal等に必要
- `@hotwired/turbo-rails`: Turbo DriveとTurbo Stream
- `@hotwired/stimulus`: modal/toast controller
- `@fortawesome/*`: Font Awesome
- `esbuild`: `app/javascript`配下を`app/assets/builds`へbundle

重要なscript:

```json
"build": "esbuild app/javascript/*.* --bundle --sourcemap --format=esm --outdir=app/assets/builds --public-path=/assets"
```

`app/javascript/application.js`を起点に、Bootstrap CSS、Bootstrap JS、Stimulus、Font Awesome、独自CSSをまとめてbuildします。

### `Procfile.dev`

`bin/dev`で起動するプロセスを定義します。

```text
web: env RUBY_DEBUG_OPEN=true bin/rails server
js: yarn build --watch
```

つまり`bin/dev`を実行すると、Rails serverとesbuild watchが同時に起動します。

## routes

### `config/routes.rb`

実働demoのURLを定義します。

```ruby
resources :demo1s, path: "demo1"
resources :demo2s, path: "demo2"
resources :demo3s, path: "demo3", only: %i[ index create update destroy ]

root "demo1s#index"
```

ポイント:

- controller名はRails慣習どおり`demo1s_controller`
- URLは見やすく`/demo1`、`/demo2`、`/demo3`
- `demo3`は一覧上編集型なので、`show/new/edit`ルートは不要
- rootは`demo1s#index`

## Application共通ファイル

### `config/application.rb`

Railsアプリ全体設定です。

このテンプレートでは`lib/generators`をautoload対象外にしています。

理由:

- generatorはRailsアプリ実行時のアプリケーションコードではない
- Zeitwerkが`lib/generators/crud_pattern/crud_pattern_generator.rb`を通常autoload対象として読むと、期待するconstant名とgeneratorのnamespaceがずれてエラーになる
- generatorは`bin/rails generate`時にRails generatorとして読み込まれればよい

該当設定:

```ruby
config.autoload_lib(ignore: %w[assets generators tasks])
```

### `app/controllers/application_controller.rb`

全controllerの親です。

このテンプレートではPagyをcontrollerで使えるようにしています。

```ruby
include Pagy::Method
```

これにより各controllerで以下が使えます。

```ruby
@pagy, @records = pagy(:offset, Model.order(created_at: :desc), limit: 10)
```

またRails 8標準の`allow_browser versions: :modern`も入っています。

### `app/helpers/application_helper.rb`

全view共通helperです。

このテンプレートではPagyのBootstrap用helperを使うために以下をincludeしています。

```ruby
include Pagy::NumericHelpers
```

`app/views/shared/_pagination.html.slim`で`bootstrap_series_nav`を使うために必要です。

### `app/models/application_record.rb`

全modelの親です。

このテンプレートではRansack 4系に必要な検索許可設定をここへ置いています。

```ruby
def self.ransackable_attributes(_auth_object = nil)
  column_names
end

def self.ransackable_associations(_auth_object = nil)
  reflect_on_all_associations.map { |association| association.name.to_s }
end
```

すべてのカラムと関連を検索対象として許可する設定です。ひな形では扱いやすさを優先していますが、本番アプリでは必要な属性だけに絞る判断もしてください。

### `config/initializers/pagy.rb`

Pagyの読み込みと初期設定です。

```ruby
require "pagy"
require "pagy/toolbox/paginators/method"
require "pagy/toolbox/helpers/bootstrap/series_nav"

Pagy::OPTIONS[:limit] = 10
```

ポイント:

- Pagy 43系では`pagy(:offset, collection, ...)`形式を使う
- Bootstrap用のページャは`bootstrap_series_nav`
- 一覧は基本10件ごとに表示

## Ransack検索

各一覧画面にはRansack検索フォームがあります。

実働demoの検索条件:

- keyword: `title_or_body_cont`
- boolean: `active_eq`

URL例:

```text
/demo1?q[title_or_body_cont]=sample&q[active_eq]=true
/demo2?q[title_or_body_cont]=sample&q[active_eq]=false
/demo3?q[title_or_body_cont]=sample
```

検索フォームはGETで送信します。検索条件がURL queryに残るため、ブラウザバック、URL共有、Pagyのページ遷移と相性がよいです。

Ransack 4系では検索可能な属性をmodel側で許可する必要があります。このテンプレートでは`ApplicationRecord`で全model共通の許可設定をしています。

```ruby
def self.ransackable_attributes(_auth_object = nil)
  column_names
end

def self.ransackable_associations(_auth_object = nil)
  reflect_on_all_associations.map { |association| association.name.to_s }
end
```

ひな形として広めに許可しています。実アプリで検索対象を制限したい場合は、各modelでこの2つのmethodをoverrideしてください。

## ページ番号と検索条件の引き継ぎ

Pagyのページ番号とRansackの検索条件はURL queryに入ります。

例:

```text
/demo2?page=2&q[title_or_body_cont]=sample&q[active_eq]=true
```

この状態で編集、削除、モーダル表示、一覧上保存を行う場合、リンク先やフォーム送信先にも同じqueryを付けておかないと、Turbo Stream更新時にcontroller側の`load_demoXs`が1ページ目・検索条件なしで一覧を再取得してしまいます。

そのため、このテンプレートでは一覧上のリンクやフォームURLに`request.query_parameters`を渡しています。

例:

```slim
= link_to edit_demo2_path(demo2, request.query_parameters), data: { modal_trigger: true }

- form_url = demo2.persisted? ? demo2_path(demo2, request.query_parameters) : demo2s_path(request.query_parameters)
= form_with model: demo2, url: form_url do |form|
```

Demo3のような一覧上編集でも同じです。

```slim
= form_with model: demo3, url: demo3_path(demo3, request.query_parameters)
= link_to demo3_path(demo3, request.query_parameters), data: { turbo_method: :delete }
```

この設計により、2ページ目で保存した後も2ページ目の一覧partialが返り、検索中に保存・削除しても検索条件が維持されます。

さらに、controllerの`load_demoXs`では共通の`pagy_index_options`を使います。

```ruby
@pagy, @demo2s = pagy(:offset, @q.result.order(created_at: :desc), **pagy_index_options(demo2s_path))
```

`pagy_index_options`は`ApplicationController`にあります。

```ruby
def pagy_index_options(path)
  {
    limit: 10,
    path: path,
    querify: lambda { |query_params|
      (request.request_parameters.keys + request.path_parameters.keys).each do |key|
        query_params.delete(key)
        query_params.delete(key.to_s)
      end
    }
  }
end
```

`path:`はページャのリンク先を一覧URLに固定します。
Turbo Stream更新時のrequest pathは`/demo2/:id`のようなmember URLになることがあるため、`path:`を指定しないと、更新後に描画されたページャがmember URLを基準にリンクを作り、次のページ遷移がshow画面へ向かう原因になります。

`querify:`はページャURLからrequest body由来の値とpath parameter由来の値を除外します。
PATCH/POSTのrequestには`demo2[title]`のようなフォーム送信値も含まれるため、そのままだとページャURLに保存フォームの値が混入します。
一方で、URL queryとして渡された`q`や将来追加する`status`、`tab`のようなGET条件は残るため、汎用テンプレートとして拡張しやすくしています。

## JavaScriptとCSS

### `app/javascript/application.js`

フロントエンドのentrypointです。

読み込んでいるもの:

- Turbo
- Stimulus controllers
- Bootstrap CSS
- Bootstrap JS
- 独自CSS
- Font Awesome

重要な処理:

```js
import { Turbo } from "@hotwired/turbo-rails";
import "./controllers";

import "bootstrap/dist/css/bootstrap.min.css";
import "bootstrap";

import "./styles/main.css";
```

Bootstrap CSSはRailsの`app/assets/stylesheets`ではなく、`app/javascript`経由でbundleします。

Font Awesome:

```js
library.add(faPlus, faEye, faPenToSquare, faTrashCan);
dom.watch();
```

使うアイコンだけをimportして`library.add`します。
`fas`や`far`を丸ごと登録するとbundleが大きくなるため、このテンプレートでは明示的なアイコン登録にしています。

これによりSlim内で以下のように書けます。

```slim
i.fa-solid.fa-plus
i.fa-regular.fa-eye
```

独自Turbo Stream action:

```js
Turbo.StreamActions.close_modal = function () { ... }
```

これはモーダル型CRUDで保存成功後に共通モーダルを閉じるためのactionです。

`app/views/demo2s/create.turbo_stream.slim`などから以下のように呼びます。

```slim
= turbo_stream.action :close_modal, "shared-modal"
```

### `app/javascript/controllers/application.js`

Stimulus applicationを起動します。

```js
const application = Application.start()
window.Stimulus = application
```

`window.Stimulus`を公開しているため、`application.js`内の`close_modal` stream actionからcontrollerを取得できます。

### `app/javascript/controllers/index.js`

Stimulus controllerの登録ファイルです。

登録しているcontroller:

- `modal`
- `toast`

重要なのは以下です。

```js
application.register("modal", ModalController)
application.register("toast", ToastController)
```

`data-controller="modal"`や`data-controller="toast"`で使えるようになります。

### `app/javascript/controllers/modal_controller.js`

共通Bootstrap Modalを操作するStimulus controllerです。

主な役割:

- モーダルをBootstrap JSで初期化する
- 一覧上のリンククリック時にHTMLをfetchする
- fetchしたHTMLを`shared-modal-content`へ差し込む
- モーダルを表示する
- 閉じた時に中身を空にする

重要なtarget:

- `dialog`: `.modal`本体
- `content`: `.modal-content`

`handleDocumentClick(event)`:

- `data-modal-trigger`を持つリンクだけを拾う
- 通常クリック以外、修飾キー付きクリック、すでにpreventされたイベントは無視する
- 対象リンクの通常遷移を止める
- `open(trigger)`へ渡す

`open(trigger)`:

- triggerの`href`をfetch
- response HTMLをmodal contentへ挿入
- modalをshow

`close()`:

- Bootstrap modalをhide

Turbo Streamの`close_modal` actionから呼ばれます。

### `app/javascript/controllers/toast_controller.js`

Bootstrap Toastを表示するStimulus controllerです。

`shared/_flash_message.html.slim`内のtoast要素に`data-controller="toast"`を付けています。

connect時に以下を実行します。

```js
Toast.getOrCreateInstance(this.element, { delay: 4000 }).show();
```

つまりflashがTurbo Streamで差し替えられるたびに、toastが自動で表示されます。

### `app/javascript/styles/main.css`

独自CSSです。

定義しているクラス:

- `.crud-page`: CRUD画面全体の上下余白
- `.crud-table-actions`: 操作ボタン列の幅を詰める
- `.crud-inline-input`: 一覧上編集のinput最小幅
- `.crud-empty-state`: レコードなし表示

Bootstrapで足りない微調整だけをここに置きます。

### `app/assets/builds/*`

esbuildの出力先です。

主な生成物:

- `application.js`
- `application.css`
- sourcemap

直接編集しません。

編集するのは`app/javascript`配下です。

## Layoutと共通partial

### `app/views/layouts/application.html.slim`

全画面共通layoutです。

重要な読み込み:

```slim
= stylesheet_link_tag "application", "data-turbo-track": "reload"
= javascript_include_tag "application", "data-turbo-track": "reload", type: "module"
```

CSSは`app/assets/builds/application.css`を読みます。
JSは`app/assets/builds/application.js`を読みます。

body:

```slim
body
  = render "shared/navbar"
  = render "shared/flash_message"
  = render "shared/modal"
  main#main_content
    = yield
```

ポイント:

- modal controllerは`shared/_modal.html.slim`内の共通モーダル領域だけに置く
- Navbarは全画面共通
- flash toastはTurbo Streamで差し替えられる
- 共通modalは常にDOM上に置いておく
- `main_content`は通常ページ型CRUDの登録/更新成功時に部分更新するtarget

### `app/views/shared/_navbar.html.slim`

共通Navbarです。

役割:

- `/demo1`
- `/demo2`
- `/demo3`

を切り替える入口です。

Bootstrapの`navbar`を使っています。

現在のcontrollerに応じて`active` classを付けます。

```slim
class: ["nav-link", ("active" if controller_name == "demo1s")]
```

### `app/views/shared/_modal.html.slim`

共通Bootstrap Modalです。

```slim
#shared-modal-controller data-controller="modal"
  #shared-modal.modal.fade data-modal-target="dialog"
    .modal-dialog.modal-lg.modal-dialog-scrollable
      #shared-modal-content.modal-content data-modal-target="content"
```

ポイント:

- `#shared-modal`はTurbo Streamの`close_modal` target
- `#shared-modal-controller`はmodal controllerのscope
- `#shared-modal-content`はモーダル内HTMLを差し替えるtarget
- `data-modal-target="dialog"`はBootstrap Modal本体
- `data-modal-target="content"`はfetchしたHTMLを入れる場所
- `data-modal-trigger`を持つリンクをクリックしたときだけ、modal controllerがHTMLをfetchして開く

モーダル型CRUDでは、show/new/editのHTMLだけをfetchしてここに表示します。

### `app/views/shared/_flash_message.html.slim`

flashをBootstrap Toastとして表示します。

外側に固定IDがあります。

```slim
#flash_messages
```

Turbo Streamで以下のように差し替えます。

```slim
= turbo_stream.replace "flash_messages", partial: "shared/flash_message"
```

`flash.now[:notice]`をセットしてこのpartialを置換すると、toast controllerがconnectし、toastが表示されます。

notice:

- `text-bg-success`

alert/error:

- `text-bg-danger`

その他:

- `text-bg-primary`

### `app/views/shared/_pagination.html.slim`

PagyのBootstrapページャです。

```slim
- if pagy.last > 1
  .d-flex.justify-content-center.mt-3
    == pagy.send(:bootstrap_series_nav, classes: "pagination pagination-sm mb-0")
```

Pagy 43のBootstrap helperはprotected寄りの実装なので、ここでは`send`経由で呼んでいます。

各一覧partialから以下のように使います。

```slim
= render "shared/pagination", pagy: pagy
```

### `app/views/*/_search_form.html.slim`

Ransack検索フォームは各CRUD配下に置きます。

例:

```text
app/views/demo1s/_search_form.html.slim
app/views/demo2s/_search_form.html.slim
app/views/demo3s/_search_form.html.slim
```

indexからは以下のように呼びます。

```slim
= render "search_form", q: @q
```

検索フォームを`shared`に置かない理由:

- 実アプリでは検索項目が画面ごとに違う
- label、placeholder、select候補、日付範囲、関連modelのselectなどが画面固有になる
- 共通化すると引数が増え、partialの見通しが悪くなる
- ひな形としては「各CRUDが自分の検索フォームを持つ」方が編集しやすい

各検索フォームで共通して守る方針:

- GET methodで検索条件を送る
- `scope: :q`でRansack形式のquery parameterにする
- 現在値は`params[:q]`から復元する
- Resetリンクで検索条件なし一覧へ戻す

Demoの検索フォームは同じ項目ですが、あえて各CRUD配下に分けています。実装時はこのpartialを画面ごとの検索条件に合わせて直接編集します。

## Demo1: 通常ページCRUD

URL:

```text
/demo1
```

特徴:

- 一覧は通常ページ
- 参照は通常ページ
- 新規作成は通常ページ
- 編集は通常ページ
- 登録/更新成功時はTurbo Streamで`main_content`をshow画面へ更新
- 削除成功時はTurbo Streamで一覧部分を更新

### `app/models/demo1.rb`

Demo1のActive Record modelです。

カラム:

- `title:string`
- `body:text`
- `active:boolean`

バリデーションは現状ありません。
必要に応じてここに追加します。

### `app/controllers/demo1s_controller.rb`

Demo1のcontrollerです。

主なaction:

- `index`: `load_demo1s`でPagyつき一覧を取得
- `show`: 参照画面
- `new`: 新規画面
- `edit`: 編集画面
- `create`: HTMLならshowへredirect、Turbo Streamなら`create.turbo_stream.slim`
- `update`: HTMLならshowへredirect、Turbo Streamなら`update.turbo_stream.slim`
- `destroy`: HTMLなら一覧へredirect、Turbo Streamなら`destroy.turbo_stream.slim`

重要なprivate method:

```ruby
def load_demo1s
  @q = Demo1.ransack(params[:q])
  @pagy, @demo1s = pagy(:offset, @q.result.order(created_at: :desc), **pagy_index_options(demo1s_path))
end
```

`destroy.turbo_stream.slim`で一覧を再描画するため、destroy時も`load_demo1s`を呼びます。

### `app/views/demo1s/index.html.slim`

Demo1の一覧ページです。

役割:

- ページタイトル設定
- 画面見出し表示
- Newボタン表示
- `_list` partialを描画

一覧本体はここに直接書かず、`_list.html.slim`に分けています。

理由:

- 通常表示でもTurbo Stream更新でも同じ一覧HTMLを使うため
- `destroy.turbo_stream.slim`から同じpartialを再利用するため

### `app/views/demo1s/_list.html.slim`

Demo1一覧の本体です。

外側ID:

```slim
#demo1s_list
```

Turbo Stream更新targetです。

中身:

- `table`
- title/body/active列
- show/edit/deleteボタン
- empty state
- Pagyページャ

削除後はこのpartialごと置換します。

### `app/views/demo1s/_form.html.slim`

Demo1の新規・編集フォームです。

`new.html.slim`と`edit.html.slim`から共通利用します。

役割:

- validation error表示
- title/body/active入力
- Saveボタン
- Backボタン

`form_with model: demo1`なので、Turboが有効な状態では送信時にTurbo StreamのAccept headerが付きます。

### `app/views/demo1s/new.html.slim`

新規作成画面です。

`@demo1`を`_form`へ渡します。

### `app/views/demo1s/edit.html.slim`

編集画面です。

既存`@demo1`を`_form`へ渡します。

### `app/views/demo1s/show.html.slim`

参照画面です。

登録/更新成功後のTurbo Streamで、`main_content`へこのテンプレートを差し込みます。

つまり通常GETでも使い、Turbo Stream部分更新でも使います。

### `app/views/demo1s/create.turbo_stream.slim`

Demo1作成成功時のTurbo Stream viewです。

```slim
= turbo_stream.update "main_content", template: "demo1s/show"
= turbo_stream.replace "flash_messages", partial: "shared/flash_message"
```

やっていること:

- ページ全体reloadではなく、`main_content`だけshow画面へ更新
- toast表示用に`flash_messages`を差し替え

### `app/views/demo1s/update.turbo_stream.slim`

Demo1更新成功時のTurbo Stream viewです。

内容はcreateと同じです。

- `main_content`をshow画面へ更新
- toastを表示

### `app/views/demo1s/destroy.turbo_stream.slim`

Demo1削除成功時のTurbo Stream viewです。

```slim
= turbo_stream.replace "demo1s_list", partial: "demo1s/list", locals: { demo1s: @demo1s, pagy: @pagy }
= turbo_stream.replace "flash_messages", partial: "shared/flash_message"
```

やっていること:

- 一覧部分だけ再描画
- toast表示

## Demo2: モーダルCRUD

URL:

```text
/demo2
```

特徴:

- 一覧は通常ページ
- 参照はモーダル
- 新規作成はモーダル
- 編集はモーダル
- 登録/更新成功時は一覧だけ更新し、モーダルを閉じる
- 登録/更新失敗時はモーダル内だけ更新する

### `app/models/demo2.rb`

Demo2のActive Record modelです。

カラム:

- `title:string`
- `body:text`
- `active:boolean`

### `app/controllers/demo2s_controller.rb`

Demo2のcontrollerです。

特徴:

- `show/new/edit`は`layout: false`
- モーダルに差し込むHTMLだけ返す
- `create/update/destroy`はHTMLとTurbo Streamの両方に対応

`new`:

```ruby
@demo2 = Demo2.new
render layout: false
```

`edit`:

```ruby
render layout: false
```

登録/更新成功時:

- `load_demo2s`
- `flash.now`
- あとは`create.turbo_stream.slim`または`update.turbo_stream.slim`へ任せる

登録/更新失敗時:

- HTMLなら`layout: false`でformを返す
- Turbo Streamなら`new.turbo_stream.slim`または`edit.turbo_stream.slim`

### `app/views/demo2s/index.html.slim`

Demo2一覧ページです。

Newボタン:

```slim
data: { modal_trigger: true }
```

これによりリンク先を通常遷移せず、modal controllerがfetchして共通モーダルへ表示します。

### `app/views/demo2s/_list.html.slim`

Demo2一覧本体です。

外側ID:

```slim
#demo2s_list
```

Turbo Stream更新targetです。

show/editリンクも`data-modal-trigger="true"`を持ちます。

### `app/views/demo2s/_form.html.slim`

Demo2のモーダル内フォームです。

特徴:

- `.modal-footer`を含む
- Cancelボタンは`data-bs-dismiss="modal"`
- Saveボタンは`form.button`

登録/更新が成功するとTurbo Streamで一覧更新とモーダルclose。
失敗するとTurbo Streamで`shared-modal-content`をフォームHTMLに更新します。

### `app/views/demo2s/show.html.slim`

モーダル内参照画面です。

layoutなしで返され、共通モーダルの`.modal-content`に入ります。

### `app/views/demo2s/new.html.slim`

モーダル内新規作成画面です。

`.modal-header`と`.modal-body`を含みます。

### `app/views/demo2s/edit.html.slim`

モーダル内編集画面です。

`.modal-header`と`.modal-body`を含みます。

### `app/views/demo2s/create.turbo_stream.slim`

Demo2作成成功時のTurbo Stream viewです。

やっていること:

- `demo2s_list`を更新
- `flash_messages`を更新
- `shared-modal`を閉じる

```slim
= turbo_stream.action :close_modal, "shared-modal"
```

### `app/views/demo2s/update.turbo_stream.slim`

Demo2更新成功時のTurbo Stream viewです。

createと同じく:

- 一覧更新
- toast表示
- モーダルclose

### `app/views/demo2s/destroy.turbo_stream.slim`

Demo2削除成功時のTurbo Stream viewです。

やっていること:

- 一覧更新
- toast表示

削除は一覧上のボタンから行うため、モーダルcloseは不要です。

### `app/views/demo2s/new.turbo_stream.slim`

Demo2作成失敗時のTurbo Stream viewです。

```slim
= turbo_stream.update "shared-modal-content", template: "demo2s/new"
```

モーダル全体ではなく、モーダルのcontentだけを更新します。

### `app/views/demo2s/edit.turbo_stream.slim`

Demo2更新失敗時のTurbo Stream viewです。

```slim
= turbo_stream.update "shared-modal-content", template: "demo2s/edit"
```

入力エラーがあってもモーダルを閉じず、フォームを差し替えます。

## Demo3: 一覧上編集CRUD

URL:

```text
/demo3
```

特徴:

- 一覧だけで完結する
- 一覧1行目に新規作成フォームがある
- 各行が編集フォームになっている
- 保存ボタンでその行を更新
- 登録/更新/削除後は一覧部分だけ更新

### `app/models/demo3.rb`

Demo3のActive Record modelです。

カラム:

- `title:string`
- `body:text`
- `active:boolean`

### `app/controllers/demo3s_controller.rb`

Demo3のcontrollerです。

action:

- `index`
- `create`
- `update`
- `destroy`

show/new/editはありません。

`before_action`:

```ruby
before_action :set_demo3, only: %i[ update destroy ]
```

`create/update/destroy`成功時は:

- `load_demo3s`
- `flash.now`
- `*.turbo_stream.slim`で一覧部分更新

### `app/views/demo3s/index.html.slim`

Demo3一覧ページです。

役割:

- 見出し表示
- `_list` partialを描画

一覧上編集の複雑なHTMLは`_list`へ隔離しています。

### `app/views/demo3s/_list.html.slim`

Demo3一覧本体です。

外側ID:

```slim
#demo3s_list
```

Turbo Stream更新targetです。

1行目:

- 新規作成フォーム
- `form_id = "new_demo3_inline_form"`
- 入力欄は`form`属性で外側formに紐付け

既存行:

- 各行に`form_id = dom_id(demo3, :inline_form)`
- inputは`form`属性で行ごとのformに紐付け
- 保存ボタンは該当行formをsubmit
- 削除ボタンはTurbo method delete

boolean checkbox:

```slim
= hidden_field_tag "demo3[active]", "0", form: form_id
= check_box_tag "demo3[active]", "1", demo3.active, form: form_id
```

未チェック時にも`active=0`が送られるようにhidden fieldを置いています。

### `app/views/demo3s/create.turbo_stream.slim`

Demo3作成成功時のTurbo Stream viewです。

やっていること:

- `demo3s_list`更新
- toast表示

### `app/views/demo3s/update.turbo_stream.slim`

Demo3更新成功時のTurbo Stream viewです。

やっていること:

- `demo3s_list`更新
- toast表示

### `app/views/demo3s/destroy.turbo_stream.slim`

Demo3削除成功時のTurbo Stream viewです。

やっていること:

- `demo3s_list`更新
- toast表示

## DB

### `db/migrate/20260707014325_create_demo1s.rb`

Demo1用tableを作成します。

カラム:

- `title`
- `body`
- `active`
- timestamps

### `db/migrate/20260707014330_create_demo2s.rb`

Demo2用tableを作成します。

カラムはDemo1と同じです。

### `db/migrate/20260707014336_create_demo3s.rb`

Demo3用tableを作成します。

カラムはDemo1と同じです。

### `db/seeds.rb`

動作確認用データを投入します。

各demoに35件ずつ作成します。

```ruby
[Demo1, Demo2, Demo3].each do |model|
  35.times do |index|
    ...
  end
end
```

35件あるため、Pagyの10件ページングがすぐ確認できます。

`find_or_create_by!`を使っているので、同じseedを何度実行しても同じtitleのデータは重複しません。

## generator

### `lib/generators/crud_pattern/crud_pattern_generator.rb`

CRUDひな形を生成するRails generator本体です。

呼び出し例:

```sh
bin/rails generate crud_pattern Article title:string body:text published:boolean --pattern=modal
```

引数:

- `name`: model名
- `attributes`: `field:type`形式の配列

option:

- `--pattern=page`
- `--pattern=modal`
- `--pattern=inline`

主な処理:

- patternの妥当性チェック
- attribute必須チェック
- model生成
- controller生成
- views生成
- route追加

`generated_attributes`:

Rails generatorが渡すattributeを扱います。

Rails 8.1では既に`GeneratedAttribute`になっているケースがあるため、二重parseしないようにしています。

`searchable_attributes`:

Ransackのkeyword検索対象にする属性を選びます。

優先する型:

- `string`
- `text`

たとえば`name:string description:text enabled:boolean`なら、以下のpredicateを生成します。

```ruby
name_or_description_cont
```

`keyword_predicate`:

`searchable_attributes`からRansack predicate名を組み立てます。

`keyword_label`:

検索フォームに表示するlabelを組み立てます。

`boolean_attribute`:

最初のboolean属性を検索フォームのselect対象にします。

たとえば`enabled:boolean`なら以下を生成します。

```ruby
enabled_eq
```

`field_input`:

通常form用のinput生成文字列を返します。

型ごとの挙動:

- boolean: checkbox
- text: textarea
- integer/float/decimal: number field
- date: date field
- datetime/time: datetime field
- その他: text field

`inline_field_input`:

一覧上編集用のinput生成文字列を返します。

重要な点:

- inputは`form: form_id`で行ごとのformに紐付け
- booleanはhidden field + checkbox
- 未チェック時にも`0`が送られる

`inline_new_field_input`:

一覧上の新規作成行用input生成文字列を返します。

### `lib/generators/crud_pattern/templates/page/controller.rb.tt`

通常ページ型controllerテンプレートです。

生成されるcontrollerは:

- index/show/new/edit/create/update/destroyあり
- Pagyつき一覧
- Ransack検索つき一覧
- HTML fallbackあり
- Turbo Streamは`*.turbo_stream.slim`に任せる

### `lib/generators/crud_pattern/templates/page/views/*`

通常ページ型viewテンプレートです。

主な生成物:

- `_form.html.slim`
- `_list.html.slim`
- `_search_form.html.slim`
- `index.html.slim`
- `show.html.slim`
- `new.html.slim`
- `edit.html.slim`
- `create.turbo_stream.slim`
- `update.turbo_stream.slim`
- `destroy.turbo_stream.slim`

通常ページ型では、create/update成功時に`main_content`をshow画面へ更新します。

indexでは同じCRUD配下の`_search_form.html.slim`を使います。生成時の属性からkeyword検索predicateとboolean検索predicateを自動設定しますが、実装時は画面ごとの検索条件に合わせて編集する前提です。

### `lib/generators/crud_pattern/templates/modal/controller.rb.tt`

モーダル型controllerテンプレートです。

生成されるcontrollerは:

- index/show/new/edit/create/update/destroyあり
- Pagyつき一覧
- Ransack検索つき一覧
- show/new/editは`layout: false`
- create/update失敗時はモーダル内をTurbo Streamで更新
- 成功時は一覧更新 + toast + modal close

### `lib/generators/crud_pattern/templates/modal/views/*`

モーダル型viewテンプレートです。

主な生成物:

- `_form.html.slim`
- `_list.html.slim`
- `_search_form.html.slim`
- `index.html.slim`
- `show.html.slim`
- `new.html.slim`
- `edit.html.slim`
- `create.turbo_stream.slim`
- `update.turbo_stream.slim`
- `destroy.turbo_stream.slim`
- `new.turbo_stream.slim`
- `edit.turbo_stream.slim`

`new.turbo_stream.slim`と`edit.turbo_stream.slim`は、validation error時にモーダル内フォームを差し替えるためのものです。

indexでは同じCRUD配下の`_search_form.html.slim`を使います。検索後もモーダル表示リンクはそのまま使えます。

### `lib/generators/crud_pattern/templates/inline/controller.rb.tt`

一覧上編集型controllerテンプレートです。

生成されるcontrollerは:

- index/create/update/destroyのみ
- show/new/editなし
- Pagyつき一覧
- Ransack検索つき一覧
- 成功時は一覧partialをTurbo Stream更新
- 失敗時はindexをunprocessable entityで再描画

### `lib/generators/crud_pattern/templates/inline/views/*`

一覧上編集型viewテンプレートです。

主な生成物:

- `_list.html.slim`
- `_search_form.html.slim`
- `index.html.slim`
- `create.turbo_stream.slim`
- `update.turbo_stream.slim`
- `destroy.turbo_stream.slim`

`_list.html.slim`に新規作成行と編集可能な既存行が入ります。

indexでは同じCRUD配下の`_search_form.html.slim`を使います。検索結果に対して一覧上編集できます。

## Turbo Stream設計

このテンプレートでは、controllerに以下のようなDOM操作を直接書かない方針です。

```ruby
render turbo_stream: [
  turbo_stream.replace(...)
]
```

かわりに、Rails標準のview解決に寄せています。

```ruby
format.turbo_stream
```

そして以下のようなファイルを置きます。

```text
create.turbo_stream.slim
update.turbo_stream.slim
destroy.turbo_stream.slim
```

理由:

- controllerが薄くなる
- DOM更新内容がview側に集まる
- generatorテンプレートとして見通しがよい
- Railsの慣習に近い
- 各CRUDパターンの差分をファイル単位で比較しやすい

## 変更するときの目安

### 一覧の列を増やす

対象:

- model migration
- strong params
- `_list.html.slim`
- `_form.html.slim`
- show view
- generatorならattributeを指定して生成

### モーダルのサイズを変える

対象:

- `app/views/shared/_modal.html.slim`

例:

- `.modal-lg`
- `.modal-xl`
- `.modal-dialog-scrollable`

### toastの見た目を変える

対象:

- `app/views/shared/_flash_message.html.slim`
- `app/javascript/controllers/toast_controller.js`

### ページング件数を変える

対象:

- `config/initializers/pagy.rb`
- 各controllerの`limit: 10`
- generator controllerテンプレートの`limit: 10`

### 新しいCRUDパターンを増やす

対象:

- `lib/generators/crud_pattern/crud_pattern_generator.rb`
- `lib/generators/crud_pattern/templates/新pattern`

pattern validationにも新しい名前を追加します。

## 現在の検証コマンド

最低限:

```sh
bin/rails zeitwerk:check
yarn build
```

DB込み:

```sh
bin/rails db:migrate
bin/rails db:seed
bin/dev
```

generator確認:

```sh
bin/rails generate crud_pattern Sample title:string body:text active:boolean --pattern=page --pretend
bin/rails generate crud_pattern Sample title:string body:text active:boolean --pattern=modal --pretend
bin/rails generate crud_pattern Sample title:string body:text active:boolean --pattern=inline --pretend
```
