


-----------------------------------

CREATE PROCEDURE [Usp_RTN_GetAllZipCodeAutoComplete]

/*
Author	  : Sandip Patel
Date		  : 22 - Oct - 2018
Description : Retrive the All Zip Code, City, State, Country for AutoComplete
They need starting with not contains word.

EXEC  [dbo].[Usp_RTN_GetAllZipCodeAutoComplete] '0000'

Revised - Toseef - 06-April-2023 - Reason CAB-9157
*/
-- DECLARE
@ZipCode VARCHAR(50) = NULL,
@CountryID  INT      = 1
AS
     BEGIN
         BEGIN TRY
		 IF Object_ID('tempdb..#TZipcode') IS NOT NULL
		 BEGIN
			DROP TABLE #TZipcode;
		 END
		  SELECT TOP 50 ZM.ZIPCodeID,
                                   ZM.CityName,
                                   ZM.StateShortName,
                                   ZM.ZIPCode,
                                   ZM.CountryName,
                                   ZM.CountryShortName 
					INTO #TZipcode
                    FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK)
					 WHERE ((@ZipCode IS NOT NULL AND @ZipCode <> '' AND ZIPCode LIKE @ZipCode+'%') 
						OR ((@ZipCode IS NULL OR @ZipCode = '') AND 1=1))
						AND ((@CountryID > 0 AND ZM.CountryID = @CountryID) OR (@CountryID =0 AND 1=1))
                     ORDER BY ZIPCode
             IF EXISTS
             (
                 SELECT 1
                 FROM #TZipcode ZM WITH (NOLOCK)
             )
                 BEGIN
                     SELECT   ZM.ZIPCodeID,
                                   ZM.CityName,
                                   ZM.StateShortName,
                                   ZM.ZIPCode,
                                   ZM.CountryName,
                                   ZM.CountryShortName
                     FROM    #TZipcode ZM             
                     ORDER BY ZIPCode
                     OPTION(RECOMPILE);
                 END;
             ELSE
                 BEGIN
                    
					SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

