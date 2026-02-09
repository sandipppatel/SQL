CREATE PROCEDURE [Usp_AdminHeader_Concluded] 
/*
Author		: Haresh
Created On	: 24-Jun-16 
Description	: AdminHeader Concluded details...............
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_Concluded]
				@PageNo = 1,
				@PageSize = 500,
				@ActionID = 7,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@LocationDI = 1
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

			

		SELECT  COUNT(ms.MultipleSelectionID) OVER() TotalCount  
				,MS.MultipleSelectionID
				,CLI.ClientName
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
				,ActionTakenDate = ISNULL(enddate.EEDate,E.ModifiedDate) 
				,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection ms WITH (NOLOCK)
						inner join UserMaster UM WITH (NOLOCK) on  ms.UserID=um.UserID --and um.RoleID=8 
							where SelectionID= SS.SelectionID and ms.ActionTaken=3)
				,ATM.ActionName as CurrentAction
				,SubmissionStatus = HSM.HiringStatusText 				
				,AM.DisplayUserName as AccountManager
				,EPSD.ProjectStatusComment
				,ems.EmploymentProjectStatusText
				,CTM.CityName +','+ STM.StateShortName AS Location
		FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
					AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID
			INNER JOIN SingleSelection SLS WITH(NOLOCK)	
				ON SLS.SelectionID=SS.SelectionID
			INNER JOIN ActionMaster ATM WITH (NOLOCK) ON 
				SLS.ActionID = ATM.ActionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
				ON JTM.JobTitleID=RM.JobTitleID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
				on OAM.OfferAcceptedID = oTxn.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
				on HSM.HiringStatusID=OAM.HiringStatusID

			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID
			LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
				ON RVM.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
				ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)
				ON AM.UserID=RUT.AccountManager
			INNER JOIN Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (			
								SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd  WITH(NOLOCK)
							) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
				ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				LEFT join  CandidateContactTxn CCTX WITH (NOLOCK)		on CCTX.CandidateID=CM.CandidateID
					LEFT join AddressMaster ADM WITH (NOLOCK)		on ADM.AddressID = CCTX.AddressID
					LEFT join ZIPCodeMaster ZM WITH (NOLOCK)		on ZM.ZIPCodeID= ADM.ZIPCodeID
					LEFT join CityMaster CTM WITH (NOLOCK)		on CTM.CityID= ZM.CityID
					LEFT join StateMaster STM WITH (NOLOCK)		on STM.StateID=CTM.StateID
			INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=Ss.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=MS.UserID
		WHERE EPSD.EmploymentProjectStatusMasterID not in (1)
		AND CAST( ISNULL(enddate.EEDate,E.ModifiedDate) AS DATE) 
							BETWEEN  CAST(@StartDate AS DATE)
								AND CAST(@EndDate AS DATE)	
		 
			AND CLI.ClientID <> 110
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

