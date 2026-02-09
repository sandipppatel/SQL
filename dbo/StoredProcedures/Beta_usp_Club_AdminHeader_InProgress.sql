


CREATE PROCEDURE [Beta_usp_Club_AdminHeader_InProgress]
/*
Author		: Haresh Kyada
Created On	: 03/08/2021
Description	: AdminHeader InProgress (Employement On Borading Status) details...............

EXEC Beta_usp_Club_AdminHeader_InProgress 1,50,1,0,'01/01/2019','10/30/2019',0,1081,0,0,NULL,8,3

*/
@PageNo INT = 1
,@PageSize INT = 10
,@CompanyID INT  = 0
,@Type INT = 0 -------- 1 = day, 2 = week, 3 = Month, 4 = quarter, 5 = years , 0 = Custom Date range
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL--Nehal
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
,@HiringStatusID INT=1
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

		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END
		--Start Nehal
		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		--End
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END
		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @PageSize

		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID
		
		
		SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)						
		SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))

				
		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END

		DECLARE @UserTemp TABLE (UserID INT );
		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT DISTINCT UM.UserID
				FROM UserMaster UM WITH (NOLOCK) 
					INNER JOIN RoleMaster RM WITH (NOLOCK) 
						ON RM.RoleID=UM.RoleID
				WHERE UM.CompanyID= @CompanyID
					AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead
					OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead
					OR ((@RoleID=8)	AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter
					)
					AND um.IsActive=1					
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1	
			END

		DECLARE @TmpFinal as TABLE (MultipleSelectionID INT,RequirementID INT ,UserID INT,ActionTaken INT,PositionsOpened INT,EmploymentProjectStatusMasterID INT,SubmissionStatus INT) 
	
			
			
			--hired
			if(@HiringStatusID=2)
				BEGIN
					INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
					SELECT Ms.MultipleSelectionID,S.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM Selection S WITH (NOLOCK)
						INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
						INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
						LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					WHERE Ms.CompanyID = @CompanyID
						AND SS.ActionID = 7
						AND Ms.ActionTaken = 7
						AND OAM.HiringStatusID = @HiringStatusID
						AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)

					END	
			ELSE if(@HiringStatusID=1)
				BEGIN
					INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
					SELECT Ms.MultipleSelectionID, S.RequirementID,MSAction.UserID,77 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM Selection S WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					WHERE Ms.CompanyID = @CompanyID
						AND	SS.ActionID = 7
						AND Ms.actionTaken = 7
						AND OAM.HiringStatusID = @HiringStatusID
						AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate
			
				END
			ELSE if(@HiringStatusID=3)
				BEGIN
					INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
						SELECT Ms.MultipleSelectionID, S.RequirementID,MSAction.UserID,78.ActionTaken,PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM Selection S WITH (NOLOCK)
						INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
						INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					WHERE Ms.CompanyID = @CompanyID
						AND SS.ActionID = 7
						AND Ms.actionTaken = 7
						AND OAM.HiringStatusID = 3
						AND isnull(oam.ModifiedDate,oam.CreatedDate)BETWEEN  @StartDate AND @EndDate	
		
				END
		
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
				,AccountManager.DisplayUserName as AccountManager
				,UMSDM.DisplayUserName as ServiceDeliveryManager
				,UMBDM.DisplayUserName as BusinessDevelopmentManager
				,pnm.PortalNameText
				,@HiringStatusID as HiringStatusID
				,nullif(RFNHM.ReasonForNotHiredText,'')+ ' : '+ OAM.Comment AS  Comments
				,Oam.ReasonForNotHiredID
			 from  @TmpFinal CC 
				Inner join MultipleSelection MS WITH (NOLOCK) ON CC.MultipleSelectionID=MS.MultipleSelectionID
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
				
				INNER JOIN RequirementMaster RM with(nolock) ON RM.RequirementID=CC.RequirementID
				INNER JOIN JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CMs WITH (NOLOCK) on cms.ClientID=RM.ClientID
				LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) on Rvm.RequirementID=RM.RequirementID
				LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) on cct.ClientContactTxnID=rvm.ClientContactTxnID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID	
				LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID=RL.AddressID
				
				LEFT JOIN UserMaster UMsub  ON cc.UserID=UMsub.UserID
				
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				Left join ReasonForNotHiredMaster RFNHM WITH (NOLOCK) on  RFNHM.ReasonForNotHiredID=OAM.ReasonForNotHiredID
				
				
				LEFT JOIN RequirementUserTxn RT WITH(NOLOCK)
					ON RT.RequirementID=CC.RequirementID
				
				LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn BDM WITH(NOLOCK)
					ON BDM.RequirementID=CC.RequirementID

				LEFT JOIN UserMaster UMBDM WITH(NOLOCK)
					ON UMBDM.UserID=BDM.BDMUserID

				LEFT JOIN UserMaster AccountManager WITH(NOLOCK)
					ON AccountManager.UserID=RT.AccountManager
				LEFT JOIN UserMaster UMSDM WITH(NOLOCK)
					ON UMSDM.UserID=RT.SDMID
				LEFT JOIN UserMaster TeamLead WITH(NOLOCK)
					ON TeamLead.UserID=RT.TeamLead
				
				LEFT JOIN CategoryMaster Cat WITH(NOLOCK) ON Cat.CategoryID=RM.CategoryID
				WHERE 
					(((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND  UMsub.UserID IN(SELECT UserID FROM @UserTemp) )
					)	
				AND Cat.ClubID=ISNULL(@ClubID,Cat.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)--Nehal
					
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

