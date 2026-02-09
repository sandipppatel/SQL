


CREATE PROCEDURE [usp_Get_StateMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 21-01-2016
-- Description	: Get Single Record of dbo.StateMaster
-- Parameters	: Exec [usp_Get_StateMaster]  1
-- =============================================
 -- Parameters for StateMaster table
 @StateID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				SM.StateID, 
  				SM.StateName,
  				SM.StateShortName,
  				SM.CountryID,
				SM.RegionID
  				--,CM.CountryName,
  				--,CM.CountryShortName
  		FROM dbo.StateMaster SM WITH(NOLOCK)
  			INNER JOIN dbo.CountryMaster CM WITH(NOLOCK) 
  				ON	SM.CountryID = CM.CountryID
			INNER JOIN dbo.RegionMaster RM WITH(NOLOCK) 
  				ON	SM.RegionID = RM.RegionID
  		WHERE StateID= @StateID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

