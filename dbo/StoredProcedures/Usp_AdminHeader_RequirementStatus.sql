




CREATE PROCEDURE [Usp_AdminHeader_RequirementStatus] 
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader RequirementStatus details.
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_RequirementStatus] 
				@PageNo = 1,
				@PageSize = 500,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@Location = 'ALL',
				@StatusID = N'1' 
				 
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
	,@StatusID int=0
	,@ClientAccountTypeID INT=0

AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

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
		IF @LocationID = 0 OR @LocationID IS NULL	
		BEGIN
			SET @LocationID = 1
		END
		
		CREATE Table #UserByLocation(UserID int)
		
		--get  user by location
		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END

		-- get requirement ats by client account
		CREATE Table #ClientAccountRequirment(RequirementID int)
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END


		INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
 
				
	SELECT COUNT(RM.RequirementID) OVER() TotalCount
		,CMs.ClientName
		,isnull(cct.ClientContactName,'--') as VendorManager
		,isnull(cct.ContactNumber,'') as ContactNumber
		,RM.RequirementCode
		,isnull(RC.DisplayUserName,'--') as SubmittedFor
		,RM.RequirementID
		,JTM.JobTitleText
		,PositionsOpened=case when isnull(PositionsOpened,0)=0 then 1 else 
							PositionsOpened
						end
		,Slots=case when isnull(Slots,0)=0 then 1 else 
						Slots
					end
		,TotalSubmission =  isnull(
				(SELECT Count(0)
				FROM dbo.Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE ss.ActionID >= 3
					AND SS.ActionID NOT IN (
						8
						,9
						)
					AND S.RequirementID = RM.RequirementID
				),0)
		,ReadyToSubmit = isnull(
			(SELECT Count(0)
				FROM dbo.Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) 
						ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) 
						ON MS.SelectionID = S.SelectionID
					INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) 
						ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) 
						ON SM.SubmissionID = ST.SubmissionID
				WHERE ss.ActionID = 3
					AND SM.SubmissionStatus = 1
					AND s.RequirementID = rm.RequirementID
				),0)
		,ActiveSubmission =  isnull(
			(SELECT Count(0)
				FROM dbo.Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) 
						ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) 
						ON MS.SelectionID = S.SelectionID
					INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) 
						ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) 
						ON SM.SubmissionID = ST.SubmissionID
				WHERE ss.ActionID = 3
					AND SM.SubmissionStatus = 2
					AND s.RequirementID = rm.RequirementID
				),0)
				--,MailIn =  isnull(
				--	(SELECT COUNT(requirementID)
				--	FROM dbo.EmailReceiveFromSvcRequirement MI WITH (NOLOCK)
				--	WHERE MI.RequirementID = RM.RequirementID
				--	),0)
				--,MailOut = isnull(
				--	(SELECT COUNT(requirementID)
				--	FROM dbo.EmailToCandidate MU
				--	WHERE MU.RequirementID = RM.RequirementID
				--	),0)			
			 from RequirementMaster RM WITH (NOLOCK)
				inner join JobTitleMaster JTM WITH (NOLOCK) 
					on JTM.JobTitleID=RM.JobTitleID
				inner join ClientMaster CMs WITH (NOLOCK)  
					on cms.ClientID=RM.ClientID
				left join RequirementVMSManager RVM WITH (NOLOCK) 
					on Rvm.RequirementID=RM.RequirementID
				left join ClientContactTxn CCT WITH (NOLOCK) 
					on cct.ClientContactTxnID=rvm.ClientContactTxnID
				left join RequirementUserTxn RUT WITH (NOLOCK) 	
					on RUT.RequirementID=RM.RequirementID
				left join UserMaster RC WITH (NOLOCK) 
					on RC.UserID=RUt.ResourceCoordinator				
				--left join LocationMaster LM WITH (NOLOCK) 
				--	on LM.LocationID = RC.LocationID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=RM.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=RC.UserID
		Where RM.RequirementID IN (
				SELECT RequirementID
					FROM RequirementStatusTxn
						WHERE StatusID = @StatusID
				)
			AND RM.RequirementID IN (
				SELECT RequirementID
					FROM RequirementDates
						WHERE CAST( ModifiedDate AS DATE) 
							BETWEEN  CAST(ISNULL(@StartDate, ModifiedDate) AS DATE)
								AND CAST(ISNULL(@EndDate, ModifiedDate) AS DATE)			 				
				)
			--AND LM.LocationID = @LocationID
			ORDER BY RM.RequirementID 
		Offset @firstRecord rows
		FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);

		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

