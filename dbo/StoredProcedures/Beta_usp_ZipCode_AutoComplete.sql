
CREATE PROCEDURE [Beta_usp_ZipCode_AutoComplete]
--============================================
	--Author		: Haresh Kyada
	--Date			: 21/08/2018
	--Description	: exec [Beta_usp_ZipCode_AutoComplete] 1,'350' 
					--They need starting with not contains word.
--============================================
	@CompanyID TINYINT=NULL
	,@ZipCode varchar(50) = NULL
AS
BEGIN
	BEGIN TRY
		IF(@ZipCode is not null and @ZipCode<>'')
			BEGIN

				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM Beta_vw_ZipcodeDetail ZM WITH (NOLOCK)
				WHERE CompanyID=@CompanyID AND ZIPCode like @ZipCode+'%'
				ORDER BY ZIPCode		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT TOP 10 ZM.ZIPCodeID, ZM.CityName , ZM.StateShortName, ZM.ZIPCode ,ZM.CountryName,ZM.CountryShortName
				FROM Beta_vw_ZipcodeDetail ZM WITH (NOLOCK)
				WHERE CompanyID=@CompanyID
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

