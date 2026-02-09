
CREATE PROCEDURE [usp_GetAllZipCodeAutoComplete]
/*
Author		: Shailesh Desai
Date		: 09 - July - 2018
Description : Retrive the [usp_GetAllZipCodeAutoComplete] 
They need starting with not contains word.
*/
	@ZipCode varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
		IF(@ZipCode is not null and @ZipCode<>'')
			BEGIN

				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK)
				WHERE ZIPCode like @ZipCode+'%'
				ORDER BY ZIPCode		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK)
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

