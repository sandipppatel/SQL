CREATE PROCEDURE  [Beta_usp_AdminHeader_Concluded] 
/*
Author		: Haresh
Created On	: 02/22/2020
Description	: AdminHeader Concluded details...............
*/
@PageNo INT = 1
,@PageSize INT = 10
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@FilterBy INT=1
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
		
		SELECT  ROW_NUMBER() OVER (ORDER BY Ss.SelectionID) AS RecordNo
				,RM.RequirementID				
				,CLI.ClientName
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
				,cat.CategoryName

				,ATM.ActionName as CurrentAction
				,CONVERT(VARCHAR(12),ISNULL(enddate.EEDate,E.ModifiedDate),101)as ActionTakenDate
				,UMsub.DisplayUserName

				,hsm.HiringStatusText 
				,UMAM.DisplayUserName as AccountManager
				,UMSDM.DisplayUserName as ServiceDeliveryManager
				,UMBDM.DisplayUserName as BusinessDevelopmentManager
				
				,EPSD.ProjectStatusComment
				,ems.EmploymentProjectStatusText				
		FROM EmploymentOfferAcceptedTXN eOTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eOTxn.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) 
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK)
				ON SS.SelectionID=MS.SelectionID
			INNER JOIN SingleSelection SLS WITH(NOLOCK)	
				ON SLS.SelectionID=SS.SelectionID
			INNER JOIN ActionMaster ATM WITH (NOLOCK) 
				ON SLS.ActionID = ATM.ActionID
			
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=SS.CandidateID
			LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)
				ON  CCTX.CandidateID=CM.CandidateID
			LEFT JOIN Beta_vw_AddressDetail Ad 
				ON Ad.AddressID=CCTX.AddressID 

			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=SS.RequirementID
			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
				ON JTM.JobTitleID=RM.JobTitleID
			LEFT JOIN  CategoryMaster cat WITH (NOLOCK) 
				ON cat.CategoryID=RM.CategoryID
			
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
				ON RL.RequirementID=RM.RequirementID	
			LEFT JOIN Beta_vw_AddressDetail REQAD 
				ON REQAD.AddressID=RL.AddressID
			
			INNER JOIN ClientMaster CLI WITH(NOLOCK)
				ON CLI.ClientID=RM.ClientID
			
			LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK)
				ON RVM.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH(NOLOCK)
				ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
			
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT OUTER JOIN UserMaster UMAM WITH (NOLOCK)
				ON UMAM.UserID=RUT.AccountManager
			LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID=RUT.SDMID
			
			LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) 
				ON txnBDM.RequirementID=RM.RequirementID
			LEFT JOIN UserMaster UMBDM WITH (NOLOCK)
				ON UMBDM.UserID=txnBDM.BDMUserID

				

			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)		
				ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)	
				ON HSM.HiringStatusID=OAM.HiringStatusID

			LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3			
				LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID=MSSub.UserID	

			INNER JOIN Employment E WITH(NOLOCK)
				ON E.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
									ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
									FROM EmploymentEnd  WITH(NOLOCK)
							) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
			INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eOTxn.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) 
				ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
		WHERE eOTxn.CompanyID= @CompanyID 
		AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
		AND CAST( ISNULL(enddate.EEDate,E.ModifiedDate) AS DATE) 
			BETWEEN  CAST(@StartDate AS DATE)
			AND CAST(@EndDate AS DATE)	
		AND CLI.ClientID <> 110
		AND ( (@FilterBy=1 AND 1=1)
			OR (@FilterBy=2 and epsd.EmploymentProjectStatusMasterID in(2,3,4,5,6,7))
			OR (@FilterBy=3 and epsd.EmploymentProjectStatusMasterID in(8))
			OR (@FilterBy=4 and epsd.EmploymentProjectStatusMasterID in(9))
			OR (@FilterBy=5 and epsd.EmploymentProjectStatusMasterID in(12))
			OR (@FilterBy=6 and epsd.EmploymentProjectStatusMasterID in(6))
			)
		AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))	
				
			--Order by (Select NULL)
			--OFFSET @FIRSTRECORD ROWS
			--FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

