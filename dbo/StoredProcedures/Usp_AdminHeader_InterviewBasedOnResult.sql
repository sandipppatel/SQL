CREATE PROCEDURE [Usp_AdminHeader_InterviewBasedOnResult]
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader Interview details.
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_InterviewBasedOnResult]
				@PageNo = 1,
				@PageSize = 500,
				@ActionID = 7,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@LocationID = 1 
				 
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int=0
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT = 1
	,@ClientAccountTypeID INT=0
	,@InterViewResultID INT=0
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			BEGIN
				SET @PageSize = 10
			END
		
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
			END; 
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

		 

		
		select COUNT(MS.MultipleSelectionID) OVER() TotalCount
				,CMs.ClientName
				,isnull(cct.ClientContactName,'--') as VendorManager
				,isnull(cct.ContactNumber,'') as ContactNumber
				,RM.RequirementCode
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,am.ActionName as CurrentAction
				,ms.ActionTakenDate
				,isnull(RC.DisplayUserName,'--') as SubmittedFor
				--,UM.DisplayUserName as SubmittedBy
				,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection 	ms WITH (NOLOCK)
						inner join UserMaster UM  WITH (NOLOCK) on  ms.UserID=um.UserID --um.RoleID=8 and
							where SelectionID= s.SelectionID  and ms.ActionTaken=3)
				,CM.CandidateID
				,RM.RequirementID
				,JTM.JobTitleText
				,irm.InterviewResultID
				,irm.InterviewResultText
				,IReminder.ReminderSendDate
				,IM.InterviewID
				,RC.UserID as RCID
				,FORMAT(IM.InterviewDateTime , 'MM/dd/yyyy HH:mm') as 'InterviewDateTime' --Added by Nikita Shah 
				,CTM.CityName +','+ STM.StateShortName AS Location
		from MultipleSelection MS WITH (NOLOCK) 
			inner join SingleSelection SS WITH (NOLOCK) on ss.SelectionID=MS.SelectionID
			inner join Selection S WITH (NOLOCK) on S.SelectionID=Ms.SelectionID
			INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
			INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK) ON IRM.InterviewResultID= IM.InterviewResultID
			left outer join (select max(ReminderSendDate)as ReminderSendDate,IR.InterviewID from InterviewReminder 
				IR WITH (NOLOCK) group by IR.InterviewID) as IReminder on  IReminder.InterviewID=IM.InterviewID
			inner Join CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
			inner join RequirementMaster RM  WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
			inner join JobTitleMaster JTM  WITH (NOLOCK) on JTM.JobTitleID=RM.JobTitleID
			inner join ClientMaster CMs WITH (NOLOCK) on cms.ClientID=RM.ClientID
			left join RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID=RM.RequirementID
			left join ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID=rvm.ClientContactTxnID
			inner join ActionMaster AM WITH (NOLOCK) on SS.ActionID=AM.ActionID
			left join RequirementUserTxn RUT WITH (NOLOCK) on RUT.RequirementID=RM.RequirementID
			left join UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator
			inner join UserMaster UM WITH (NOLOCK)on um.UserID=Ms.UserID
			LEFT  join  CandidateContactTxn CCTX WITH (NOLOCK)		on CCTX.CandidateID=CM.CandidateID
			LEFT  join AddressMaster ADM WITH (NOLOCK)		on ADM.AddressID = CCTX.AddressID
			LEFT  join ZIPCodeMaster ZM WITH (NOLOCK)		on ZM.ZIPCodeID= ADM.ZIPCodeID
			LEFT  join CityMaster CTM WITH (NOLOCK)		on CTM.CityID= ZM.CityID
			LEFT  join StateMaster STM WITH (NOLOCK)		on STM.StateID=CTM.StateID	
			INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE MS.ActionTaken>= 5
			AND (MS.ActionTaken NOT IN (8,9,10))
			AND IM.InterviewResultID = @InterViewResultID ----- Pending
			AND  IM.InterviewDateTime BETWEEN  @StartDate AND @EndDate
			ORDER BY Ms.MultipleSelectionID asc
		--Offset @firstRecord rows
		--Fetch Next @pageSize rows only option (recompile);
		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

