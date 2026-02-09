CREATE PROCEDURE [Beta_usp_AdminHeader_Shortlisted] 
/*
	Author		: Haresh
	Created On	: 02/19/2020
	Description	: AdminHeader Assessment details...............
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
	,@ClientAccountTypeID INT=0	
	,@CompanyID INT=0
	,@LogInUserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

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
			END 
		--CREATE Table #UserByLocation(UserID int)
		
		--get  user by location
		--IF @LocationID = 1
		--	BEGIN
		--		INSERT INTO #UserByLocation
		--			SELECT UserID FROM UserMaster WITH(NOLOCK)
		--	END
		--ELSE
		--	BEGIN
		--		INSERT INTO #UserByLocation
		--			SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
		--	END

		-- get requirement ats by client account
		--CREATE Table #ClientAccountRequirment(RequirementID int)
		--IF @ClientAccountTypeID=0
		--	BEGIN
		--		SET @ClientAccountTypeID=NULL
		--	END


		--INSERT INTO #ClientAccountRequirment
		--		SELECT rm.RequirementID
		--			FROM RequirementMaster RM WITH(NOLOCK) 
		--				INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
		--			WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	

				
			SELECT 
				RM.RequirementID				
				,CMs.ClientName
				,ISNULL(cct.ClientContactName,'--') as ClientContactName
				,ISNULL(cct.ContactNumber,'') as ContactNumber
				,RM.RequirementCode
				,REQAD.BaseAddress as RequirementLocation				
				,JTM.JobTitleText
				
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,Ad.BaseAddress	as CandidateLocation

				,am.ActionName as CurrentAction
				,convert(varchar(12),ms.ActionTakenDate,101)as ActionTakenDate
				,UM.DisplayUserName
				,COUNT(MS.MultipleSelectionID) OVER() TotalCount
			 from Selection S WITH (NOLOCK) 
				INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=S.SelectionID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) on S.SelectionID=Ms.SelectionID
				INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
				
				LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=MSSub.UserID	

				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID 

				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID=AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID=RM.RequirementID				
				
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
				LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID 				
				--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
				WHERE Ms.CompanyID=@CompanyID
					AND MS.ActionTaken = 4
					AND SS.ActionID >= 4
					AND (Ss.ActionID NOT IN (8,9,10))
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND CAST( MS.ActionTakenDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
							AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
							AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))		 		
					ORDER BY Ms.MultipleSelectionID asc
				--Offset @firstRecord rows
				--Fetch Next @pageSize rows only option(Recompile);


		--DROP TABLE #UserByLocation
		--DROP TABLE #ClientAccountRequirment
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

