CREATE PROCEDURE [Usp_Tracking_Resume_API] 
/*
Author		:	Haresh Kyada
Created ON.	:	07/06/2016
Description :	Summery Report of Resume API Tracking
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@PortalNameID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 20

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 
		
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
				,TotalView=count(cm.CandidateID)
				,CreatedDate=CONVERT(varchar, cp.CreatedDate, 101)
				,TotalCount=count(0) over()
			from CandidateMaster cm with(nolock)
				inner join CandidatePortal cp with(nolock)
					on cp.CandidateID=cm.CandidateID
				inner join UserMaster um with(nolock)
					on um.UserID=cp.CreatedBy
			where 
			CONVERT(date,cp.CreatedDate) >=@StartDate and CONVERT(date,cp.CreatedDate) <= @EndDate
					and cp.PortalNameID=@PortalNameID 
			group by cp.CreatedBy,um.DisplayUserName,CONVERT(varchar, cp.CreatedDate, 101)
				,um.UserID
			order by CONVERT(varchar, cp.CreatedDate, 101)
				Offset @firstRecord rows
			Fetch Next @pageSize rows only OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

