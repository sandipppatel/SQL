CREATE PROCEDURE [Usp_Tracking_User_API_Click] 
/*
Author		:	Shailesh Desai
Created ON.	:	07/02/2019
Description :	Summery Report of User Portal Click Resume API Tracking
*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@PortalNameID INT=NULL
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
		
		SELECT	ROW_NUMBER() OVER (ORDER BY um.userID) AS RecordNo
				,um.UserID
				,um.DisplayUserName
				,TotalView = COUNT(cm.CandidateID)				
				,TotalCount= COUNT(1) OVER()
			FROM CandidateMaster cm WITH(NOLOCK)
				inner join CandidatePortal cp WITH(NOLOCK)
					on cp.CandidateID=cm.CandidateID
				inner join UserMaster um WITH(NOLOCK)
					on um.UserID=ISNULL(cp.CreatedBy,55)
			WHERE  UM.IsActive = 1
			AND CONVERT(date,cp.CreatedDate) >= @StartDate and CONVERT(date,cp.CreatedDate) <= @EndDate
					and cp.PortalNameID=@PortalNameID 
			GROUP BY cp.CreatedBy,um.DisplayUserName
				,um.UserID			
			Having COUNT(1) > 0
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

