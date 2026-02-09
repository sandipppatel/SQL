CREATE PROCEDURE [Beta_Usp_Career_GetAllZipCodeAutoComplete]
/*
Author		: Apeksha Patel
Date		: 18-March-2019
Description : Retrive the [Beta_Usp_Career_GetAllZipCodeAutoComplete] 
They need starting with not contains word.
*/
	@ZipCode varchar(50) = NULL,
	@CountryID INT = 0
AS
BEGIN
	BEGIN TRY
			DECLARE @CountryCompanyID INT = 1

			 --IF(@CountryID <> 0)
			 --BEGIN
				--SET @CountryCompanyID = (SELECT CompanyId FROM CountryMaster WITH(NOLOCK) WHERE CountryID = @CountryID)
			 --END

		IF(@ZipCode is not null and @ZipCode<>'')
			BEGIN

				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK)
				WHERE ZIPCode like @ZipCode+'%' AND ZM.CountryID = @CountryID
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

