CREATE PROCEDURE  [Beta_usp_ZipCode_AutoCompleteCountryBased]
--============================================
	--Author		: Shailesh Desai
	--Date			: 08/Oct/2022
	--Description	: exec [Beta_usp_ZipCode_AutoCompleteCountryBased] 1,'350' 
					--They need starting with not contains word.
--============================================
	@CountryID INT=NULL
	,@ZipCode varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
		IF(@ZipCode is not null and @ZipCode<>'')
			BEGIN

				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM Beta_vw_ZipcodeDetail ZM WITH (NOLOCK)
				WHERE CountryID = @CountryID AND ZIPCode like @ZipCode+'%'
				ORDER BY ZIPCode		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM Beta_vw_ZipcodeDetail ZM WITH (NOLOCK)
				WHERE CountryID = @CountryID
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

