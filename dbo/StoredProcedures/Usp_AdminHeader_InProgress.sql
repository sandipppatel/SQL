CREATE PROCEDURE [Usp_AdminHeader_InProgress]
/*
Author		: Sandip Patel
Created On	: 25/10/2016
Description	: AdminHeader InProgress (Employement On Borading Status) details...............
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_InProgress]
				@PageNo = 1,
				@PageSize = 500,
				@ActionID = 7,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@LocationID = 1,
				@HiringStatusID = 1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int=7
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID int = 1
	,@HiringStatusID int=1
	,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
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

		 
		----------Select * from HiringStatusMaster
		-----------   On Boarding Candidate Marge to Hired Candidate.On Boarding Status = 1
		 
		SELECT   COUNT(MS.MultipleSelectionID) OVER() TotalCount, 
				MS.MultipleSelectionID
				,CMs.ClientName
				,isnull(cct.ClientContactName,'--') as VendorManager
				,isnull(cct.ContactNumber,'') as ContactNumber
				,RM.RequirementCode
				,RM.RequirementID
				,JTM.JobTitleText
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
				,CM.Email
				,CM.Home
				,CM.Mobile
				,CM.Fax
				,CM.Work
				,CM.WorkExt
				,ms.ActionTakenDate
				--,UM.DisplayUserName as SubmittedBy -commented by nehal	
				,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection ms WITH (NOLOCK)
						inner join UserMaster UM WITH (NOLOCK) on  ms.UserID=um.UserID --and um.RoleID=8 
							where SelectionID= S.SelectionID and ms.ActionTaken=3)	
				,am.ActionName as CurrentAction
				,SubmissionStatus =  hsm.HiringStatusText 
				,ActM.DisplayUserName as AccountManager
				,CTM.CityName +','+ STM.StateShortName AS Location
				,cat.CategoryName
				,pnm.PortalNameText
			 from MultipleSelection MS WITH (NOLOCK) 
				INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK)		on S.SelectionID=Ms.SelectionID
				INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) 	ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID= OAM.HiringStatusID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
				LEFT JOIN  CandidatePortal cp WITH (NOLOCK) on cp.CandidateID=CM.CandidateID
				LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID=Cp.PortalNameID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
				LEFT JOIN  CategoryMaster cat WITH (NOLOCK) on cat.CategoryID=RM.CategoryID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) on cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID=rvm.ClientContactTxnID
				INNER JOIN ActionMaster AM WITH (NOLOCK) on SS.ActionID=AM.ActionID
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) on RUT.RequirementID=RM.RequirementID
				LEFT JOIN  UserMaster ActM WITH (NOLOCK) on ActM.UserID=RUt.AccountManager
				INNER JOIN UserMaster UM WITH (NOLOCK)on um.UserID=Ms.UserID
				inner join  CandidateContactTxn CCTX WITH (NOLOCK)		on CCTX.CandidateID=CM.CandidateID
				inner join AddressMaster ADM WITH (NOLOCK)		on ADM.AddressID = CCTX.AddressID
				inner join ZIPCodeMaster ZM WITH (NOLOCK)		on ZM.ZIPCodeID= ADM.ZIPCodeID
				inner join CityMaster CTM WITH (NOLOCK)		on CTM.CityID= ZM.CityID
				inner join StateMaster STM WITH (NOLOCK)		on STM.StateID=CTM.StateID
				INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
			WHERE SS.ActionID = 7
				AND Ms.ActionTaken = 7
				AND OAM.HiringStatusID = 1 
				AND CAST( OAM.CreatedDate AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATE)
						AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATE)
				--AND EPSD.EmploymentProjectStatusMasterID is null				
			--Order by (Select NULL)
			--OFFSET @FIRSTRECORD ROWS
			--FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
		
		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

