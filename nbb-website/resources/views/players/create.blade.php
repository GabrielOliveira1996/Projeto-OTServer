@extends('layouts.app')

@section('content')
<style>
    /* Estilo para suavizar as transições de P&B para Colorido */
    .character-card img {
        transition: all 0.3s ease-in-out;
    }
    /* Quando o card estiver selecionado, destaca a imagem e a borda */
    .character-card.selected {
        border-color: #f97316 !important; /* Laranja ativo */
        box-shadow: 0 0 25px rgba(249, 115, 22, 0.5);
    }
</style>

<div class="max-w-5xl mx-auto bg-zinc-900 border-2 border-zinc-800 rounded-xl p-8 shadow-[0_0_50px_rgba(0,0,0,0.9)] relative overflow-hidden">
    <div class="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-transparent via-orange-500 to-transparent"></div>

    <h2 class="text-3xl font-black text-orange-500 mb-12 text-center tracking-widest uppercase drop-shadow-[0_2px_4px_rgba(0,0,0,0.5)]">NOVO PERSONAGEM</h2>

    <form action="{{ route('player.store') }}" method="POST" id="characterForm" class="space-y-10" autocomplete="off">
        @csrf
        
        {{-- Campo de Nome Livre de Histórico ou Autopreenchimento --}}
        <div class="max-w-md mx-auto">
            <label class="block text-xs uppercase font-bold text-zinc-400 mb-2 tracking-wider text-center">Nome do Personagem</label>
            <input type="text" id="char_name" name="name" value="" placeholder="Ex: Uzumaki Naruto" autocomplete="off" readonly onfocus="this.removeAttribute('readonly');"
                   class="w-full bg-zinc-950 border-2 @error('name') border-red-600 @else border-zinc-800 @enderror rounded-lg p-3 focus:border-orange-500 outline-none text-white text-center font-bold tracking-wide placeholder-zinc-700 transition-all shadow-inner">
            @error('name') <span class="text-red-500 text-xs font-bold block text-center mt-2">{{ $message }}</span> @enderror
        </div>

        {{-- SELEÇÃO EM GRADE ESTÁTICA (3 COLUNAS POR LINHA) --}}
        <div class="relative px-4 select-none max-w-4xl mx-auto">
            <label class="block text-xs uppercase font-bold text-zinc-400 mb-8 tracking-wider text-center">Clique para escolher a Vocação</label>
            
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-6 justify-items-center">
                @foreach($vocations as $id => $name)
                @php
                    $slug = Str::lower($name); 
                @endphp
                
                {{-- Card Clickável --}}
                <div class="character-card relative aspect-[2/3] w-full max-w-[240px] bg-gradient-to-b from-zinc-800 to-zinc-950 border-2 border-zinc-700 rounded-xl cursor-pointer transition-all duration-300 hover:border-zinc-500 group overflow-hidden" 
                     data-vocation-id="{{ $id }}">
                    
                    {{-- Input de rádio oculto interno --}}
                    <input type="radio" id="vocation_{{ $id }}" name="vocation" value="{{ $id }}" class="sr-only group-radio">
                    
                    {{-- CONTAINER CENTRALIZADO --}}
                    <div class="absolute inset-0 flex items-center justify-center p-4 pointer-events-none">
                        <div class="relative w-full h-full flex items-center justify-center">
                            
                            {{-- Imagem P&B - Aumentada com max-h-[95%] e scale-110 --}}
                            <img src="{{ asset('images/characters/' . $slug . '_black.png') }}" 
                                 alt="{{ $name }}" 
                                 class="absolute max-w-full max-h-[95%] object-contain transform scale-110 opacity-100 group-hover:opacity-50 [.selected_&]:opacity-0 filter brightness-75">
                            
                            {{-- Imagem Colorida - Aumentada com max-h-[95%] e scale-110 --}}
                            <img src="{{ asset('images/characters/' . $slug . '.png') }}" 
                                 alt="{{ $name }}" 
                                 class="absolute max-w-full max-h-[95%] object-contain transform scale-110 opacity-0 [.selected_&]:opacity-100 filter drop-shadow-[0_12px_18px_rgba(0,0,0,0.85)]">
                        </div>
                    </div>

                    {{-- Nome da Vocação na base --}}
                    <div class="absolute bottom-0 left-0 w-full bg-gradient-to-t from-black via-black/90 to-transparent pt-12 pb-5 text-center px-2 rounded-b-xl z-10">
                        <span class="vocation-title block font-black tracking-widest text-xs text-zinc-400 transition-all duration-300 [.selected_&]:text-orange-400 [.selected_&]:text-sm uppercase">
                            {{ $name }}
                        </span>
                    </div>
                </div>
                @endforeach
            </div>
        </div>

        {{-- Botões de Envio --}}
        <div class="flex flex-col sm:flex-row gap-4 pt-4 max-w-xl mx-auto">
            <a href="{{ route('dashboard') }}" class="flex-1 text-center bg-zinc-800 hover:bg-zinc-700 border border-zinc-700 text-zinc-400 font-black py-3 rounded-lg tracking-widest transition duration-200 uppercase text-sm shadow-md">
                VOLTAR
            </a>
            <button type="submit" class="flex-1 bg-gradient-to-r from-green-600 to-emerald-700 hover:from-green-500 hover:to-emerald-600 border border-green-500 text-white font-black py-3 rounded-lg tracking-widest transition duration-200 uppercase text-sm shadow-[0_4px_15px_rgba(16,185,129,0.2)]">
                CRIAR AGORA
            </button>
        </div>
    </form>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        // Limpa o input do nome
        const inputNome = document.getElementById('char_name');
        if(inputNome) {
            inputNome.value = '';
        }

        const cards = document.querySelectorAll('.character-card');

        cards.forEach(card => {
            card.addEventListener('click', function() {
                // 1. Remove a seleção visual de todos os outros cards
                cards.forEach(c => c.classList.remove('selected'));
                
                // 2. Adiciona a borda ativa estilo arcade no card clicado
                this.classList.add('selected');
                
                // 3. Ativa o input do tipo Radio correspondente para enviar via POST no PHP
                const vocationId = this.getAttribute('data-vocation-id');
                const radio = document.getElementById(`vocation_${vocationId}`);
                if (radio) {
                    radio.checked = true;
                }
            });
        });

        // Opcional: Deixar o primeiro personagem da lista já pré-selecionado ao abrir a tela
        if(cards.length > 0) {
            cards[0].click();
        }
    });
</script>
@endsection