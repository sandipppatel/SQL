


CREATE PROCEDURE [Usp_Get_vw_ZIPCodeMasterDetail]
	-- =============================================
	-- Author		: Anugrah Shrivastava
	-- Create date	: 16-08-2023
	-- Description	: Get Top 1 Record of vw_ZIPCodeMasterDetail
	-- Parameters	: Exec [Usp_Get_vw_ZIPCodeMasterDetail] @ZipCode = '34646'
	-- =============================================
	 @ZIPCode nvarchar(30)=NULL,
	 @CityName varchar(100) = NULL,
	 @StateName varchar(100) = NULL,
	 @CountryShortName varchar(3) = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT TOP 1 *
		FROM vw_ZIPCodeMasterDetail  WITH (NOLOCK)
		WHERE (ZIPCode=@ZIPCode OR @ZIPCode IS NULL)
		AND (CityName=@CityName OR @CityName IS NULL)
		AND (StateName=@StateName OR @StateName IS NULL)
		AND (CountryShortName=@CountryShortName OR @CountryShortName IS NULL)

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

