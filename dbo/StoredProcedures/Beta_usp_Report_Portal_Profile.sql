CREATE PROCEDURE [Beta_usp_Report_Portal_Profile] 
/*
Author		:	Haresh Kyada
Created ON.	:	02/03/2020
Description :	Summery Report of User Portal Click Resume API Tracking
*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@PortalNameID INT=NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		
		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;		

		IF(@PortalNameID IS NULL)
			BEGIN
				SET @PortalNameID=0
			END
		
			SELECT PM.PortalNameID,PM.PortalNameText,ISNULL(um.UserID,55) AS UserID,ISNULL(um.DisplayUserName,'Auto Generated') AS DisplayUserName,COUNT(CP.CandidateID) AS ProfileCount 
				FROM PortalNameMaster pm WITH(NOLOCK)
				LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.PortalNameID=pm.PortalNameID
				AND CP.CompanyID=@CompanyID
				--AND CreatedBy IS NOT NULL
					AND CAST( CP.CreatedDate AS DATE)
						BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
				LEFT JOIN UserMaster um WITH(NOLOCK) on um.UserID=cp.CreatedBy AND um.CompanyID=@CompanyID
				WHERE 
					((@PortalNameID>0 AND PM.PortalNameID=@PortalNameID)OR (@PortalNameID=0 and 1=1))
				GROUP BY PM.PortalNameID,PM.PortalNameText,um.UserID,um.DisplayUserName
			
				order by um.UserID desc
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

