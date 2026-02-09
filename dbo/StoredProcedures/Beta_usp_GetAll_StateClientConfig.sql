


CREATE PROCEDURE [Beta_usp_GetAll_StateClientConfig]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 17-01-2023
	-- Description	: Get All Record of dbo.StateMaster For Client Config
	-- Parameters	: Exec [Beta_usp_GetAll_StateClientConfig] 1
	-- =============================================
	-- Parameters for StateMaster table
	@CompanyID tinyint=1	
	,@countryID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		

		SELECT SM.StateID
			,SM.StateName
			,SM.StateShortName
			,SM.CountryID
			,CM.CountryName
			,SM.RegionID
			,RM.RegionName
			,Count(1) OVER () AS TotalCount
		FROM dbo.StateMaster SM WITH (NOLOCK)
			INNER JOIN dbo.CountryMaster CM WITH (NOLOCK) 
			ON SM.CountryID = CM.CountryID
			INNER JOIN dbo.RegionMaster RM WITH (NOLOCK) 
			ON SM.RegionID = RM.RegionID
		WHERE SM.CompanyID=@CompanyID 
		AND ((@countryID<>0 and sm.CountryID=@countryID))
		ORDER BY SM.StateName ASC
		
		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

