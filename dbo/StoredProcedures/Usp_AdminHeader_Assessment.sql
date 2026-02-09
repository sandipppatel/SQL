
CREATE PROCEDURE [Usp_AdminHeader_Assessment] 
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader Assessment details...............
Parameters	: 
			EXEC  [dbo].[Usp_AdminHeader_Assessment]
				@PageNo = 1,
				@PageSize = 6,
				@ActionID = 1,
				@StartDate = N'2015/07/01',
				@EndDate = N'2015/08/26',
				@LocationID = 1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int=0
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
	,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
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

				
			SELECT 
				COUNT(MS.MultipleSelectionID) OVER() TotalCount,
				CMs.ClientName
				,isnull(cct.ClientContactName,'--') as VendorManager
				,isnull(cct.ContactNumber,'') as ContactNumber
				,RM.RequirementCode
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,am.ActionName as CurrentAction
				,ms.ActionTakenDate as 'ActionTakenDate'
				,isnull(RC.DisplayUserName,'--') as SubmittedFor
				,UM.DisplayUserName as SubmittedBy
				,CM.CandidateID
				,RM.RequirementID
				,JTM.JobTitleText
				,'Pending for review' as SubmissionStatus
				,CTM.CityName +','+ SM.StateShortName AS Location				
			 from MultipleSelection MS WITH (NOLOCK) 
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID=Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK)ON S.SelectionID=Ms.SelectionID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID=AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID=RM.RequirementID
				LEFT JOIN  UserMaster RC WITH (NOLOCK) ON RC.UserID=RUt.ResourceCoordinator
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
				INNER JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
				INNER JOIN AddressMaster ADM WITH (NOLOCK) ON  ADM.AddressID = CCTX.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON  ZM.ZIPCodeID= ADM.ZIPCodeID
				INNER JOIN CityMaster CTM WITH (NOLOCK)	ON  CTM.CityID= ZM.CityID
				INNER JOIN StateMaster SM WITH (NOLOCK)	ON  SM.StateID=CTM.StateID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				where ActionTaken=@ActionID 
					AND CAST( MS.ActionTakenDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
							AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 							
				order by Ms.MultipleSelectionID asc
				Offset @firstRecord rows
				Fetch Next @pageSize rows only option(Recompile);


		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

