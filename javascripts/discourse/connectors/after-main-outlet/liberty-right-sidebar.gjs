/* eslint-disable ember/no-classic-components */
import Component from "@ember/component";
import { computed } from "@ember/object";
import { service } from "@ember/service";
import { tagName } from "@ember-decorators/component";
import bodyClass from "discourse/helpers/body-class";
import RightSidebarBlocks from "../../components/right-sidebar-blocks";

// Never render on these routes, whatever `show_in_routes` says.
// (Route names start with e.g. "admin.", "adminSiteSettings", "review.", "wizard.")
const BLOCKED_PREFIXES = ["admin", "review", "wizard"];

// Used when `show_in_routes` is empty: topic lists only
// (latest/new/top/unread, category lists, tag lists) – never /categories.
const DEFAULT_PREFIXES = ["discovery.", "tag.", "tags.show"];

@tagName("")
export default class LibertyRightSidebar extends Component {
  @service router;
  @service site;

  @computed(
    "router.currentRouteName",
    "router.currentRoute.attributes.category.slug",
    "router.currentRoute.attributes.category.parent_category_id",
    "router.currentRoute.attributes.tag.name"
  )
  get showSidebar() {
    if (this.site.mobileView) {
      return false;
    }

    const routeName = this.router?.currentRouteName ?? "";

    if (!routeName) {
      return false;
    }

    if (BLOCKED_PREFIXES.some((prefix) => routeName.startsWith(prefix))) {
      return false;
    }

    const configured = (settings.show_in_routes ?? "").trim();

    if (configured === "") {
      return (
        routeName !== "discovery.categories" &&
        DEFAULT_PREFIXES.some((prefix) => routeName.startsWith(prefix))
      );
    }

    const selectedRoutes = configured
      .split("|")
      .map((route) => route.trim())
      .filter(Boolean);

    const attrs = this.router?.currentRoute?.attributes ?? {};
    const category = attrs.category;
    const tagSlug = attrs.tag?.name;

    // every identifier the current page can be addressed by in the setting
    const candidates = [routeName];

    if (category?.slug) {
      candidates.push(`c/${category.slug}`);

      if (category.parent_category_id) {
        const parentSlug =
          category.ancestors?.[0]?.slug ?? category.parentCategory?.slug;

        if (parentSlug) {
          candidates.push(`c/${parentSlug}/${category.slug}`);
        }
      }
    }

    if (tagSlug) {
      candidates.push(`tag/${tagSlug}`);
    }

    return candidates.some((candidate) => selectedRoutes.includes(candidate));
  }

  <template>
    {{#if this.showSidebar}}
      {{bodyClass "has-right-sidebar"}}
      <div class="liberty-right-sidebar">
        <RightSidebarBlocks />
      </div>
    {{/if}}
  </template>
}
