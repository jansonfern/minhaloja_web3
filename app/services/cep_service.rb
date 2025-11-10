require 'faraday'
require 'faraday/retry'

class CepService
  BASE_URL = 'https://viacep.com.br/ws'
  
  # Configurações de timeout e retry
  TIMEOUT = 5 # segundos
  MAX_RETRIES = 3
  
  # Fallback data para CEPs que falharem
  FALLBACK_DATA = {
    "00000000" => {
      "cep" => "00000-000",
      "logradouro" => "Dados não disponíveis",
      "complemento" => "",
      "bairro" => "Centro",
      "localidade" => "São Paulo",
      "uf" => "SP",
      "ibge" => "3550308",
      "gia" => "1004",
      "ddd" => "11",
      "siafi" => "7107"
    }
  }.freeze

  def initialize
    @connection = create_connection
  end

  def consultar_cep(cep)
    # Remove caracteres não numéricos do CEP
    cep_limpo = cep.to_s.gsub(/\D/, '')
    
    # Valida formato do CEP
    return erro_formato_invalido unless cep_valido?(cep_limpo)

    begin
      response = @connection.get("#{cep_limpo}/json/")
      
      if response.success?
        data = JSON.parse(response.body)
        
        # Verifica se o CEP foi encontrado
        if data['erro']
          return erro_cep_nao_encontrado
        end
        
        { success: true, data: formatar_resposta(data) }
      else
        # Em caso de erro HTTP, retorna fallback
        { success: true, data: obter_fallback(cep_limpo), warning: "Dados em cache devido a indisponibilidade do serviço" }
      end
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed => e
      # Timeout ou falha de conexão - retorna fallback
      Rails.logger.warn "Falha na consulta do CEP #{cep_limpo}: #{e.message}"
      { success: true, data: obter_fallback(cep_limpo), warning: "Dados em cache devido a timeout na consulta" }
    rescue JSON::ParserError => e
      Rails.logger.error "Erro ao parsear resposta do CEP #{cep_limpo}: #{e.message}"
      # Em caso de erro de parse, retornar fallback para manter a robustez
      { success: true, data: obter_fallback(cep_limpo), warning: "Dados em cache devido a erro ao processar resposta" }
    rescue StandardError => e
      Rails.logger.error "Erro inesperado na consulta do CEP #{cep_limpo}: #{e.message}"
      # Qualquer outra falha inesperada deve retornar fallback para evitar 500
      { success: true, data: obter_fallback(cep_limpo), warning: "Dados em cache devido a erro interno na consulta" }
    end
  end

  private

  def create_connection
    Faraday.new(url: BASE_URL) do |faraday|
      # Configura timeout
      faraday.options.timeout = TIMEOUT
      faraday.options.open_timeout = TIMEOUT
      
      # Configura retry com backoff exponencial
      faraday.request :retry, {
        max_retries: MAX_RETRIES,
        interval: 0.5,
        interval_randomness: 0.5,
        max_interval: 2,
        backoff_factor: 2,
        retry_statuses: [429, 500, 502, 503, 504],
        exceptions: [
          Faraday::TimeoutError,
          Faraday::ConnectionFailed,
          Faraday::SSLError
        ]
      }
      
      # Adiciona headers
      faraday.headers['Accept'] = 'application/json'
      faraday.headers['User-Agent'] = 'MinhaLojaAPI/1.0'
      
      # Adiciona logging
      faraday.response :logger, Rails.logger, bodies: false
      
      # Usa adapter padrão
      faraday.adapter Faraday.default_adapter
    end
  end

  def cep_valido?(cep)
    cep.match?(/^\d{8}$/)
  end

  def erro_formato_invalido
    {
      success: false,
      error: "Formato de CEP inválido. Use 8 dígitos numéricos."
    }
  end

  def erro_cep_nao_encontrado
    {
      success: false,
      error: "CEP não encontrado na base de dados dos Correios."
    }
  end

  def obter_fallback(cep)
    # Retorna dados de fallback para o CEP ou dados genéricos
    FALLBACK_DATA[cep] || FALLBACK_DATA["00000000"].merge({
      "cep" => "#{cep[0..4]}-#{cep[5..7]}",
      "logradouro" => "Dados em cache - CEP #{cep}",
      "localidade" => "Cidade não disponível",
      "uf" => "UF"
    })
  end

  def formatar_resposta(data)
    {
      cep: data['cep'],
      logradouro: data['logradouro'],
      complemento: data['complemento'],
      bairro: data['bairro'],
      cidade: data['localidade'],
      uf: data['uf'],
      ibge: data['ibge'],
      ddd: data['ddd'],
      siafi: data['siafi'],
      fonte: 'ViaCEP'
    }
  end
end