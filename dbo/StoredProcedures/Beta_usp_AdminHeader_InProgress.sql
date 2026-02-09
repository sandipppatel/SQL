
CREATE PROCEDURE [Beta_usp_AdminHeader_InProgress]
/*
Author		: Sandip Patel
Created On	: 25/10/2016
Description	: AdminHeader InProgress (Employement On Borading Status) details...............
EXEC [dbo].[Beta_usp_AdminHeader_InProgress] @CompanyID=1, @StartDate ='2020-03-26', @EndDate = '2020-03-26' 
*/
@PageNo INT = 1
,@PageSize INT = 10
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@LocationID INT = 1
,@ClientAccountTypeID INT=0
,@HiringStatusID INT=1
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
		  SET @EndDate=DATEADD(ms, 86399997,@EndDate)

		IF @LocationID = 0 OR @LocationID IS NULL	
			BEGIN
				SET @LocationID = 1
			END;
		 
		--CREATE Table #UserByLocation(UserID int)
		
		----get  user by location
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

		---- get requirement ats by client account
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

		 
		----------Select * from HiringStatusMaster
		-----------   On Boarding Candidate Marge to Hired Candidate.On Boarding Status = 1
		 
		SELECT   ROW_NUMBER() OVER (ORDER BY S.SelectionID) AS RecordNo
				,RM.RequirementID				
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
				,cat.CategoryName

				,AM.ActionName as CurrentAction
				,CONVERT(VARCHAR(12),ms.ActionTakenDate,101)as ActionTakenDate
				,UMsub.DisplayUserName

				,hsm.HiringStatusText 
				,UMAM.DisplayUserName as AccountManager
				,UMSDM.DisplayUserName as ServiceDeliveryManager
				,UMBDM.DisplayUserName as BusinessDevelopmentManager
				,pnm.PortalNameText
				,@HiringStatusID as HiringStatusID
				,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+ OAM.Comment AS  Comments
				,Oam.ReasonForNotHiredID
			 from MultipleSelection MS WITH (NOLOCK) 
				INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK)		on S.SelectionID=Ms.SelectionID
				INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) 	ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID= OAM.HiringStatusID
				INNER JOIN ActionMaster AM WITH (NOLOCK) on SS.ActionID=AM.ActionID

				INNER JOIN CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
				LEFT JOIN  CandidatePortal cp WITH (NOLOCK) on cp.CandidateID=CM.CandidateID
				LEFT JOIN  PortalNameMaster pnm WITH (NOLOCK) on pnm.PortalNameID=Cp.PortalNameID
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID=CM.CandidateID
				LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID=CCTX.AddressID 

				INNER JOIN RequirementMaster RM WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
				LEFT JOIN  CategoryMaster cat WITH (NOLOCK) on cat.CategoryID=RM.CategoryID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) on cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID=rvm.ClientContactTxnID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID
				
				LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) on RUT.RequirementID=RM.RequirementID
				LEFT JOIN  UserMaster UMAM WITH (NOLOCK) on UMAM.UserID=RUt.AccountManager
				LEFT JOIN UserMaster UMSDM WITH (NOLOCK)on UMSDM.UserID=RUT.SDMID

				LEFT JOIN  RequirementBusinessDevelopmentManagerUserTxn txnBDM WITH (NOLOCK) on txnBDM.RequirementID=RM.RequirementID
				LEFT JOIN UserMaster UMBDM WITH (NOLOCK)on UMBDM.UserID=txnBDM.BDMUserID

				LEFT JOIN MultipleSelection MSSub WITH (NOLOCK) ON MSSub.SelectionID=Ms.SelectionID AND MSSub.ActionTaken=3			
				LEFT JOIN UserMaster UMsub WITH (NOLOCK) ON UMsub.UserID=MSSub.UserID	
				
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				Left join ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID=OAM.ReasonForNotHiredID
			WHERE Ms.CompanyID=@CompanyID 
				AND SS.ActionID = 7
				AND Ms.ActionTaken = 7
				AND ((@HiringStatusID =1 
					AND  OAM.HiringStatusID = 1  
					AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate)
					
				OR( @HiringStatusID =2 
					AND  OAM.HiringStatusID = 2  
					AND RM.ClientID<>110 
					AND CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
						AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE))	
				
				OR(@HiringStatusID =3 AND  OAM.HiringStatusID = 3 
						AND CAST( isnull(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, isnull(oam.ModifiedDate,oam.CreatedDate) ) AS DATE)
							AND CAST(ISNULL(@EndDate, isnull(oam.ModifiedDate,oam.CreatedDate) ) AS DATE))	

				)
				AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))	
				
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

