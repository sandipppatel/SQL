
CREATE PROCEDURE [Usp_SC_GetAll_ZipCodeAutoComplete]

/*
Author:      Vaibhavi Raval
Date:        23 Sept 2020
Description: Retrive the All Zip Code, City, State, Country for AutoComplete
They need starting with not contains word.
EXEC  [dbo].[Usp_SC_GetAll_ZipCodeAutoComplete] '123'
*/
@ZipCode    VARCHAR(50)     = NULL,
@CountryID  INT             = 1
AS
    BEGIN
        BEGIN TRY
            SELECT TOP 20 ZM.ZIPCodeID,
                ZM.CityID,
                ZM.CityName,
                ZM.StateID,
                ZM.StateShortName,
                ZM.StateName,
                ZM.ZIPCode,
                ZM.CountryName,
                ZM.CountryShortName,
				ZM.CountryID
            FROM vw_SC_ZIPCodeMasterDetail ZM WITH (NOLOCK)
            WHERE ((@ZipCode IS NOT NULL AND @ZipCode <> '' AND ZIPCode LIKE @ZipCode+'%') 
                    OR ((@ZipCode IS NULL OR @ZipCode = '') AND 1=1))
				AND ((@CountryID > 0 AND ZM.CountryID = @CountryID) OR (@CountryID =0 AND 1=1))
            ORDER BY ZIPCode
            OPTION(RECOMPILE);                
        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
     END;

GO

