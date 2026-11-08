package com.safehome.wrappers;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.domain.Page;

import java.util.List;

/**
 * Enveloppe standardisée pour les réponses d'API paginées.
 *
 * @param <T> Type des éléments de la page.
 */
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
@Schema(description = "Wrapper de pagination standardisé")
public class PageResponse<T> {

    @Schema(description = "Liste des éléments de la page courante")
    private List<T> content;

    @Schema(description = "Index de la page actuelle (commence à 0)", example = "0")
    private int pageNumber;

    @Schema(description = "Nombre d'éléments par page", example = "10")
    private int pageSize;

    @Schema(description = "Nombre total d'éléments existants", example = "42")
    private long totalElements;

    @Schema(description = "Nombre total de pages", example = "5")
    private int totalPages;

    @Schema(description = "Indique si c'est la dernière page", example = "false")
    private boolean last;

    public static <T> PageResponse<T> from(Page<T> page) {
        return PageResponse.<T>builder()
                .content(page.getContent())
                .pageNumber(page.getNumber())
                .pageSize(page.getSize())
                .totalElements(page.getTotalElements())
                .totalPages(page.getTotalPages())
                .last(page.isLast())
                .build();
    }
}
