//
//  SearchViewModel.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

    func searchRecipes(query: String, filters: [DietaryRestriction] = []) -> [Recipe] { //two parameters: query and filters?, returns a recipe list
        var filteredRecipes = recipes // filtered recipes is being returned
        
        if !query.isEmpty { // if there is a query
            filteredRecipes = filteredRecipes.filter { recipe in // the recipes that we're returning is being narrowed down
                recipe.name.localizedCaseInsensitiveContains(query) ||
                recipe.ingredients.joined().localizedCaseInsensitiveContains(query)
            }
        }
        //basically takes all the ingridents together and checks if the users query apprears
        for filter in filters {
            filteredRecipes = filteredRecipes.filter { recipe in
                recipe.tags.contains(filter.rawValue)
            }
        }
        //loops through all the tags
        return filteredRecipes//return what we found
    }
  
