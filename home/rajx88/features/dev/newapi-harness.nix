{
  config,
  lib,
  ...
}:
let
  # Direct new-api path for the coding-agent harnesses, using the dedicated
  # harness key so agent traffic has its own quota/limits upstream.
  # Limits and cost (USD per 1M tokens) come from the upstream copilot-api
  # /v1/models billing data (default tier, credits / 100), same as new-api ratios.
  harnessModels = [
    {
      id = "github_copilot/claude-haiku-5.5";
      name = "Claude Haiku 5.5";
      contextWindow = 1000000;
      maxTokens = 128000;
      cost = {
        input = 0.1;
        output = 0.5;
        cacheRead = 0.01;
        cacheWrite = 0.125;
      };
    }
    {
      id = "github_copilot/claude-sonnet-5.5";
      name = "Claude Sonnet 5.5";
      contextWindow = 1000000;
      maxTokens = 128000;
      cost = {
        input = 2.0;
        output = 10.0;
        cacheRead = 0.1;
        cacheWrite = 2.5;
      };
    }
    {
      id = "github_copilot/claude-opus-5.5";
      name = "Claude Opus 5.5";
      contextWindow = 1000000;
      maxTokens = 128000;
      cost = {
        input = 4.0;
        output = 20.0;
        cacheRead = 0.2;
        cacheWrite = 5.0;
      };
    }
    {
      id = "github_copilot/gemini-4-neon";
      name = "Gemini 4 Neon";
      contextWindow = 1048576;
      maxTokens = 65536;
      cost = {
        input = 3.0;
        output = 15.0;
        cacheRead = 0.15;
        cacheWrite = 0;
      };
    }
    {
      id = "github_copilot/grok-4.7";
      name = "Grok 4.7";
      contextWindow = 500000;
      maxTokens = 128000;
      cost = {
        input = 2.0;
        output = 6.0;
        cacheRead = 0.5;
        cacheWrite = 0;
      };
    }
    {
      id = "github_copilot/gpt-6-luna";
      name = "GPT-6 Luna";
      contextWindow = 1000000;
      maxTokens = 128000;
      cost = {
        input = 0.1;
        output = 0.5;
        cacheRead = 0.01;
        cacheWrite = 0.125;
      };
    }
    {
      id = "github_copilot/gpt-6.2-astra";
      name = "GPT-6.2 Astra";
      contextWindow = 1050000;
      maxTokens = 128000;
      cost = {
        input = 8.0;
        output = 40.0;
        cacheRead = 0.4;
        cacheWrite = 10.0;
      };
    }
    {
      id = "github_copilot/gpt-6.2-sol";
      name = "GPT-6.2 Sol";
      contextWindow = 1050000;
      maxTokens = 128000;
      cost = {
        input = 2.0;
        output = 10.0;
        cacheRead = 0.1;
        cacheWrite = 2.5;
      };
    }
    {
      id = "github_copilot/gpt-6.1-terra";
      name = "GPT-6.1 Terra";
      contextWindow = 1000000;
      maxTokens = 128000;
      cost = {
        input = 1.0;
        output = 5.0;
        cacheRead = 0.05;
        cacheWrite = 1.25;
      };
    }
  ];
in
{
  # omp: anthropic-messages so Claude accepts adaptive thinking.
  home.file.".omp/agent/models.yml".text = lib.generators.toYAML { } {
    providers.newapi = {
      baseUrl = "https://newapi.rx88.ws";
      api = "anthropic-messages";
      apiKey = "!cat ${config.home.homeDirectory}/.local/share/newapi/harness-key";
      models = map (m: {
        inherit (m)
          id
          name
          contextWindow
          maxTokens
          cost
          ;
        reasoning = true;
        input = [
          "text"
          "image"
        ];
      }) harnessModels;
    };
  };

  # pi: same anthropic-messages endpoint as omp. The SDK appends /v1/messages,
  # so baseUrl has no /v1.
  home.file.".pi/agent/models.json".text = builtins.toJSON {
    providers.newapi = {
      baseUrl = "https://newapi.rx88.ws";
      api = "anthropic-messages";
      apiKey = "!cat ${config.home.homeDirectory}/.local/share/newapi/harness-key";
      models = map (m: {
        inherit (m)
          id
          name
          contextWindow
          maxTokens
          cost
          ;
        reasoning = true;
        input = [
          "text"
          "image"
        ];
      }) harnessModels;
    };
  };

  # harness-key lives here, so the directory has to survive impermanence.
  home.persistence."/persist".directories = [
    ".local/share/newapi"
  ];
}
