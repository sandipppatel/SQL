



CREATE PROCEDURE [Beta_usp_GetAll_CityMasterClientConfig]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 17-01-2023	
	-- Description	: Get All Record of dbo.CityMaster Client Config
	--Parameters	: Exec [Beta_usp_GetAll_CityMasterClientConfig] 
	-- =============================================
	@CompanyID tinyint=1	
	,@StateID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT cm.CityID
			,cm.CityName
			,sm.StateID 
			,sm.StateName 
			,sm.StateShortName 
			,ctm.CountryName
			,COUNT(0) over() AS TotalCount
		FROM CityMaster cm
		inner join StateMaster sm on sm.StateID=cm.StateID
		inner join CountryMaster ctm on sm.CountryID=ctm.CountryID
		WHERE SM.CompanyID=@CompanyID 
		AND ((@StateID<>0 and sm.StateID=@StateID))
		
		ORDER BY cm.CityName ASC
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

