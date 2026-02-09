CREATE PROCEDURE [Usp_Tracking_Resume_By_User] 
/*
Author		:	Haresh Kyada
Created ON.	:	07/06/2016
Description :	Summery Report of Resume view by user
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@PortalNameID INT=NULL
	,@UserID INT=0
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
		
		
		select	cm.CandidateID
				,RM.RequirementID
				,um.DisplayUserName
				,CreatedDate= CONVERT(varchar, cp.CreatedDate, 101)
				,CandidateName=cm.FirstName + ' '+ cm.LastName
				,rm.RequirementCode
				,jtm.JobTitleText
				,rr.BillRateFromClient
				,rr.PayRateToCandidate
				,PNM.PortalNameText as PortalName
				,TotalCount=count(0) over()
		from CandidateMaster cm with(nolock)
			inner join CandidatePortal cp with(nolock)
				on cp.CandidateID=cm.CandidateID
			inner join UserMaster um with(nolock)
				on um.UserID=cp.CreatedBy
			left join Selection S with(nolock)
				on s.CandidateID=cm.CandidateID
			left join RequirementMaster rm with(nolock)
				on rm.RequirementID=s.RequirementID
			left join RequirementRate RR with(nolock)
				on rr.RequirementID=rm.RequirementID
			left join JobTitleMaster jtm with(nolock)
				on jtm.JobTitleID=rm.JobTitleID
			inner join PortalNameMAster PNM with(nolock)
				on PNM .PortalNameID=CP.PortalNameID
		where CONVERT(date,cp.CreatedDate)>=@StartDate and CONVERT(date,cp.CreatedDate)<=@EndDate
			and cp.CreatedBy=@UserID and cp.PortalNameID=@PortalNameID
		order by CONVERT(varchar, cp.CreatedDate, 101) asc
		
		--Offset @firstRecord rows
		--Fetch Next @pageSize rows only OPTION (RECOMPILE);
		
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

