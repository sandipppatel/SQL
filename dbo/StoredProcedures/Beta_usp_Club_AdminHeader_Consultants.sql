

CREATE PROCEDURE [Beta_usp_Club_AdminHeader_Consultants]
/*
Author		: Haresh
Created On	: 03/25/2021
Description	: AdminHeader active haed count details...............

-- EXEC [Beta_usp_Club_AdminHeader_Consultants]  1,50,1,0,'01/01/2019','10/30/2019',0,1081,0,0,NULL,8,1,0

*/
--Change History     
--SR.No       Name             Date                   Reason    
--1		   Brijesh Dixit	  20-Jan-2025			 CAB 11220
--2			Brijesh Dixit	   3-Jan-2025   		CAB 11220 - enhancement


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
,@FilterBy INT=1
,@OrderBy VARCHAR(50) = 'sDate'
,@SortBy BIT = 0 --Asc=0 ,desc=1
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
		
			INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
			SELECT Ms.MultipleSelectionID, S.RequirementID,MSAction.UserID,84 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM Selection S WITH (NOLOCK)
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					INNER JOIN ClientMaster CL WITH(NOLOCK) ON CL.ClientID=RM.ClientID
					LEFT JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1					
				
				LEFT JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
					WHERE Ms.CompanyID = @CompanyID
						AND SS.ActionID=7	
						AND MS.ActionTaken=7  
						AND RM.ClientID <> 110 
						AND CL.ClientAccountTypeID = 1
						AND OAM.HiringStatusID = 2  
						AND ((CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
							AND CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))
							OR (CONVERT(VARCHAR(6),EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
							AND CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)
							))
						AND ((CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)) 
						AND EPSD.EmploymentProjectStatusMasterID  NOT IN (3))	

		
			

	CREATE TABLE #Temp_Employees (SelectionID INT,CandidateID INT ,RequirementID INT ,ClientID INT ,ContractTypeID INT,
					EmploymentStartDate DATETIME,EmploymentEndDate DATETIME,ClientAccountTypeID INT,
					EmploymentProjectStatusMasterID INT,HiringStatusID INT,TotalPendingDocument INT)

	INSERT INTO #Temp_Employees(SelectionID,CandidateID,RequirementID,ClientID,ContractTypeID,EmploymentStartDate,EmploymentEndDate,ClientAccountTypeID,
			EmploymentProjectStatusMasterID,HiringStatusID,TotalPendingDocument)
		SELECT 	DISTINCT	S.SelectionID,
			CM.CandidateID,
			RM.RequirementID,
			CL.ClientID,
			OAM.ContractTypeID,
			EmploymentStartDate=ISNULL(e.EmploymentStartDate,OAM.OfferAcceptedStartDate),--if not saved in emplyment
			EmploymentEndDate=ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate)  
			,Cl.ClientAccountTypeID
			,EPSD.EmploymentProjectStatusMasterID
			,HSM.HiringStatusID	
			,PendingDocumentsCnt=(SELECT  COUNT(0)
					 FROM vw_ConsultantPendingDocument  vcd 
					 WHERE vcd.ContractTypeID=OAM.ContractTypeID
					 AND vcd.ClientID=CL.ClientID
					 AND vcd.ClientDocumentOnContractID NOT IN
					 (SELECT ISNULL(ClientDocumentOnContractID,0) 
						FROM ClientHiringDocument CHM WITH(NOLOCK)
							WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID
					))
		FROM @TmpFinal CC 
			Inner join MultipleSelection MS WITH (NOLOCK) ON CC.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=Ms.SelectionID
			INNER JOIN SingleSelection SS WITH(NOLOCK)
				ON S.SelectionID=SS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)					
				ON CM.CandidateID=S.CandidateID
			
			INNER JOIN RequirementMaster RM with(nolock) ON RM.RequirementID=CC.RequirementID
			LEFT JOIN UserMaster UMsub  ON cc.UserID=UMsub.UserID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
			LEFT JOIN UserMaster SDM WITH (NOLOCK) ON RUT.SDMID = SDM.UserID
			LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID
			LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID
			LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=RUT.TeamLead

			INNER JOIN ClientMaster CL WITH(NOLOCK)							
				ON RM.ClientID=CL.ClientID
			
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)					
				ON OAT.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)					
				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					
				ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)					
				ON HSM.HiringStatusID=OAM.HiringStatusID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					
				ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
			LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					
				ON CCTX.CandidateID=CM.CandidateID --Change made by Nehal
			LEFT OUTER JOIN Employment E WITH(NOLOCK)					
				ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
			LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID 
			LEFT JOIN OnBoardingExecutiveTxn OnBroadExe WITH(NOLOCK)
				ON OnBroadExe.OfferAcceptedID=OAM.OfferAcceptedID
			LEFT JOIN CategoryMaster Cat WITH(NOLOCK) ON Cat.CategoryID=RM.CategoryID
			WHERE 
				(((@RoleID = 2) AND RUT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND RUT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND RUT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
					OR ((@RoleID=8)	AND  UMsub.UserID IN(SELECT UserID FROM @UserTemp) )
				)	
				AND Cat.ClubID=ISNULL(@ClubID,Cat.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)--Nehal
	SELECT S.SelectionID
		,SS.ActionID
		--Candidate Details
		,CM.CandidateID
		,CM.FirstName
		,CM.LastName
		,CM.Email
		,SSN=CASE WHEN HBDC.ApplicableSSN IS NULL THEN CM.SSN ELSE HBDC.ApplicableSSN END 		
		,CandiAddres.StateShortName
		,CandiAddres.StateName
		,CandiAddres.CityName				
		,CandiAddres.ZIPCode
		,ConsultantAddress=CandiAddres.BaseAddress
		,ContactNumber=CONCAT(NULLIF(CONCAT(CM.Home,CHAR(44)),''), NULLIF(CONCAT(CM.Mobile,CHAR(44)),''), NULLIF(CONCAT(CM.Work,CHAR(44)),'')) 
		,VM.VisaName
		,CV.VisaExpiryDate
		,VisaNote=ISNULL(CV.VisaNote,'-')
		,CandidateFlag = ISNULL((SELECT TOP 1 FM.FlagName FROM CandidateFlag f WITH(NOLOCK) INNER JOIN FlagMaster FM WITH(NOLOCK) ON FM.FlagID = F.FlagID WHERE f.CandidateID = CM.CandidateID AND f.FlagID = 19),'-')
		,CandidatePortal = ISNULL((SELECT TOP 1 PNM.PortalNameText 
			FROM CandidatePortal CPL WITH(NOLOCK) 
				INNER JOIN PortalNameMaster PNM WITH(NOLOCK) 
					ON pnm.PortalNameID = CPL.PortalNameID  
				WHERE CPL.CandidateID = CM.CandidateID),'-')
		--Requirements Details
		,RM.RequirementID
		,RM.RequirementCode
		,JTM.JobTitleText
		,CL.ClientID
		,CL.ClientName
		,CCT.ClientContactName				
		,Cl.ClientAccountTypeID
		,WorkLocation=CASE WHEN RM.IsRemoteLocation=1 AND RMAddress.AddressID IS NULL THEN 'Remote' ELSE RMAddress.BaseAddress END
		,WorkCityName=RMAddress.CityName
		,WorkStateName=RMAddress.StateName
		,WorkStateShortName=RMAddress.StateShortName
		,WorkZIPCode=RMAddress.ZIPCode
		,AccountManager=AM.DisplayUserName
		,RequirementCategory=CatM.CategoryName-- Added by Nehal for Export
		,HiringManager=Isnull(chms.ClientHiringManagerName,'Pending')
		,HiringManagerEmail=chms.Email
		,HiringManagerPhone=stuff(stuff(chms.Phone, 4, 0, '-'), 8, 0, '-')	

		--Offer Accepted and employment Details
		,OfferAcceptedStartDate=CONVERT(VARCHAR(12),OAM.OfferAcceptedStartDate,101)
		,OfferAcceptedEndDate=CONVERT(VARCHAR(12),ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate),101) 
		,OAM.OfferAcceptedID
		,EOTxn.EmploymentOATXNID		
		,PendingDocument=STUFF(
				(SELECT  '-**-' + vcd.DocumentName
					 FROM vw_ConsultantPendingDocument  vcd 
					 WHERE vcd.ContractTypeID=OAM.ContractTypeID
					 AND vcd.ClientID=CL.ClientID
					 AND vcd.ClientDocumentOnContractID NOT IN
					 (SELECT ISNULL(ClientDocumentOnContractID,0) 
						FROM ClientHiringDocument CHM WITH(NOLOCK)
							WHERE chm.EmploymentOATXNID=E.EmploymentOATXNID
					) 
					FOR XML PATH ('')), 1, 0, '')
		-- Added By Shailesh Desai ON 06 AUG 2019 For Audit Compliance Pending Document Count
		,AuditComplianceRem = (SELECT Count(1)
								FROM ClientHiringDocument chm WITH(NOLOCK)
								WHERE (IsDocumentVerified IS NULL OR IsDocumentVerified = 0)
									AND chm.EmploymentOATXNID = E.EmploymentOATXNID)
		,AuditDocCount = (SELECT Count(1)
								FROM ClientHiringDocument chm1 WITH(NOLOCK)
								WHERE chm1.EmploymentOATXNID = E.EmploymentOATXNID)			
		,IsEligibleHealthInsurance=convert(BIT,CASE WHEN ( DATEADD(DAY,90,E.EmploymentStartDate)<=GETDATE()) THEN 1 ELSE 0 END )
		,BillRateFromClient=ISNULL(CONVERT(VARCHAR(12),E.BillRate),'0.00')-- +'/'+PRM.PayRateTypeText,'0.00/Hourly')
		,PayRateToCandidate=ISNULL(CONVERT(VARCHAR(12),E.PayRate),'0.00')-- +'/'+PRM.PayRateTypeText,'0.00/Hourly')
		,PRM.PayRateTypeText
		,EmploymentStartDate=CONVERT(VARCHAR(12),E.EmploymentStartDate,101)
		,EmploymentExpectedEndDate=CONVERT(VARCHAR(12),enddate.EEDate,101) 
		,SickLeaveActCityOrState=CASE WHEN slc.SickCity IS NULL THEN 
				slc.SickState 
			ELSE
				slc.SickCity
			END 
		,SickLeaveActTotalMinute=(SELECT STR(SUM(CAST(QB_Total_Minutes AS FLOAT))/60/slc.DaysafterHours,6,2) 
			FROM QuickBookTimesheetMaster QB where 
							Qb.QB_Employee_Id=EM.QB_Employee_Id
						AND CONVERT(DATETIME,QB_Txn_Date,101) >= CONVERT(DATETIME,e.EmploymentStartDate,101)
						AND CONVERT(DATETIME,QB_Txn_Date,101) <= CONVERT(DATETIME,enddate.EEDate,101)
						AND CONVERT(DATETIME,QB_Txn_Date,101)>= slc.SickleaveStartDate
						AND DATEDIFF(DAY, e.EmploymentStartDate, GETDATE()) >=slc.SLAfterDaysOfEmployement
						AND CONVERT(DATETIME,QB_Txn_Date,101) >=CONVERT(DATETIME,e.EmploymentStartDate + slc.SLAfterDaysOfEmployement,101)
				 ) 
		,FlagID=(SELECT FlagID AS EEDate FROM CandidateFlag CF WITH(NOLOCK) 
			WHERE cf.FlagID=6 AND cf.CandidateID=cm.CandidateID )  ---------- Eligible for 401K -------
		,ESD.SupervisorName		
		,DateOfBirth=CASE WHEN 1900=DATEPART(YEAR,cm.Birthdate) THEN 
				CONVERT(VARCHAR(5),cm.Birthdate,101) 
			ELSE  
				CONVERT(VARCHAR(12),cm.Birthdate,101)  
			END
		,E.EmploymentID				
		,GenderText=ISNULL(GM.GenderText,'--') -- Added by Shailesh D for Export
		,HumanRaceText=ISNULL(HRM.HumanRaceText,'--') -- Added by Shailesh D for Export
		,TenureYear=ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) as varchar),0)
		,TenureMonth=ISNULL(CAST((DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())%12) AS VARCHAR),0)
		,OnBoardingExecutive=OBETUser.DisplayUserName
		,TotalCount=COUNT(1)OVER() 
		,IsWorkingRemote =ISNULL((SELECT TOP 1 IsRemote from EmploymentRemoteDetails WITH(NOLOCK) where EmploymentOATXNID=EOTxn.EmploymentOATXNID AND IsRemote=1 AND CAST(RemoteEndDate AS DATE) >= CAST(GETDATE() AS DATE) Order by CreatedOrModifiedDate DESC),0) -- Added By Sweta Rana - COVID-19
		,JT.JobTypeID,
		Flags.UnSubscribedSMS	
										
								  
	FROM #Temp_Employees C
	INNER JOIN Selection S WITH(NOLOCK) on c.SelectionID=s.SelectionID				
	INNER JOIN SingleSelection SS WITH(NOLOCK)	on S.SelectionID=SS.SelectionID
	INNER JOIN CandidateMaster CM WITH(NOLOCK)	on CM.CandidateID=S.CandidateID
	LEFT OUTER JOIN CandidateContactTxn CandiCT 
		ON CandiCT.CandidateID=CM.CandidateID
	LEFT OUTER JOIN Beta_vw_AddressDetail CandiAddres WITH(NOLOCK) 
		ON CandiAddres.AddressID=CandiCT.AddressID
	LEFT JOIN CandidateVisa CV WITH (NOLOCK)
		ON CV.CandidateID = CM.CandidateID
	LEFT JOIN VisaMaster VM WITH (NOLOCK) 
		ON VM.VisaID = CV.VisaID
	LEFT JOIN Beta_vw_Candidate_Flags Flags ON Flags.CandidateID=CM.CandidateID 
	INNER JOIN RequirementMaster RM WITH(NOLOCK) 
		ON S.RequirementID=RM.RequirementID
	INNER JOIN JobTitleMaster JTM WITH(NOLOCK)	
		ON JTM.JobTitleID=RM.JobTitleID
	INNER JOIN ClientMaster CL WITH(NOLOCK)
		ON RM.ClientID=CL.ClientID
	LEFT JOIN RequirementLocation RL WITH (NOLOCK)  
		ON rl.RequirementID=s.RequirementID
	LEFT JOIN Beta_vw_AddressDetail RMAddress WITH(NOLOCK)
		ON RMAddress.AddressID=RL.AddressID
	INNER JOIN CategoryMaster CatM WITH (NOLOCK)
		ON CatM.CategoryID = RM.CategoryID 
	LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK)
		ON RVM.RequirementID = RM.RequirementID
	LEFT OUTER JOIN RequirementUserTxn RUM WITH(NOLOCK)
		ON RUM .RequirementID = RM.RequirementID
	LEFT OUTER JOIN UserMaster AM WITH(NOLOCK)	
		ON AM.UserID = RUM.AccountManager
	LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK)
		ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
	LEFT JOIN ( SELECT MAX(rhtxn.ClientHiringManagerID) as ClientHiringManagerID,RequirementID 
				FROM RequirementHiringManagerTxn  rhTxn WITH(NOLOCK) 
				GROUP By RequirementID				
			)hiring on hiring.RequirementID=rm.RequirementID
			left join ClientHiringManagerMaster chms with(nolock)
				on chms.ClientHiringManagerID=hiring.ClientHiringManagerID
	INNER JOIN MultipleSelection MS WITH(NOLOCK)
		ON MS.SelectionID=S.SelectionID
	INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
		ON OAT.MultipleSelectionID=MS.MultipleSelectionID
	INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
		ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
	LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH (NOLOCK)
		ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
	LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)
		ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
	LEFT OUTER JOIN Employment E WITH(NOLOCK)
		ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
	LEFT OUTER JOIN PayRateTypeMaster PRM WITH(NOLOCK)
		ON PRM.PayRateTypeID = e.PayRateTypeID
	INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
		ON HSM.HiringStatusID=OAM.HiringStatusID
	LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
		ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
	LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)				
		ON ESD .EmploymentOATXNID = EOTxn.EmploymentOATXNID
	INNER JOIN EmploymentMaster EM WITH (NOLOCK)
		ON em.EmploymentMasterID=EOTxn.EmploymentMasterID
	LEFT OUTER JOIN (
			SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
			FROM EmploymentEnd ED WITH(NOLOCK) 
			WHERE ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
					WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
					GROUP BY ED.EmploymentOATXNID 
		) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
	--For on boarding executive
	LEFT JOIN OnBoardingExecutiveTxn OBETxn WITH(NOLOCK)
				ON OBETxn.OfferAcceptedID=OAM.OfferAcceptedID
			LEFT JOIN UserMaster OBETUser WITH(NOLOCK)
				ON OBETUser.UserID=OBETxn.UserID
	--END of on boarding executive
	LEFT JOIN HumanRaceMaster HRM WITH (NOLOCK)
		ON HRM.HumanRaceID=E.HumanRaceID	-- Added by Shailesh D for Export			
	LEFT JOIN GenderMaster GM WITH (NOLOCK)
		ON GM.GenderID=E.GenderID				-- Added by Shailesh D for Export
	LEFT OUTER JOIN Beta_vw_SickLeaveAct slc ON slc.StateID=(
		CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0 
			AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0 THEN
						RMAddress.StateID
				ELSE 0
			END) 
			OR (slc.CityID=CASE WHEN RMAddress.StateID=35 OR RMAddress.StateID=35 THEN
				35
			ELSE 
				CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)=0 
					AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)=0
					AND RMAddress.CityID=slc.CityID 
					THEN	
						RMAddress.CityID
				ELSE
					CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE CityID=RMAddress.CityID)!=0 
							AND  RMAddress.CityID<>slc.CityID THEN	
						CASE WHEN (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)!=0
							AND (SELECT COUNT(0) FROM Beta_vw_SickLeaveAct WHERE StateID=RMAddress.StateID)!=0 then 
								NULL
							ELSE
								RMAddress.CityID							
							END
					ELSE
						RMAddress.CityID
					END
				END
			END)
	   LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID
																												   
	WHERE EOTxn.EmploymentOATXNID IS NOT NULL 	
	ORDER BY 
	CASE WHEN @OrderBy = 'sDate'
		AND @SortBy = 0 THEN OAM.OfferAcceptedStartDate END ASC
	,CASE WHEN @OrderBy = 'sDate'
		AND @SortBy = 1 THEN OAM.OfferAcceptedStartDate END DESC
	
	,CASE WHEN @OrderBy = 'eDate'
		AND @SortBy = 0 THEN ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) END ASC
	,CASE WHEN @OrderBy = 'eDate'
		AND @SortBy = 1 THEN ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) END DESC
	
	,CASE WHEN @OrderBy = 'client'
		AND @SortBy = 0 THEN CL.ClientName END ASC
	,CASE WHEN @OrderBy = 'client'
		AND @SortBy = 1 THEN CL.ClientName END DESC
	
	,CASE WHEN @OrderBy = 'jb'
		AND @SortBy = 0 THEN RM.RequirementCode END ASC
	,CASE WHEN @OrderBy = 'jb'
		AND @SortBy = 1 THEN RM.RequirementCode END DESC
    
	,CASE WHEN @OrderBy = 'Consultant'
		AND @SortBy = 0 THEN CM.FirstName END ASC
	,CASE WHEN @OrderBy = 'Consultant'
		AND @SortBy = 1 THEN CM.FirstName END DESC
    
	,CASE WHEN @OrderBy = 'State'
		AND @SortBy = 0 THEN CandiAddres.StateName END ASC
	,CASE WHEN @OrderBy = 'State'
		AND @SortBy = 1 THEN CandiAddres.StateName END DESC
    
	,CASE WHEN @OrderBy = 'Tenure'
		AND @SortBy = 0 THEN (DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) END ASC
	,CASE WHEN @OrderBy = 'Tenure'
		AND @SortBy = 1 THEN (DATEDIFF(m, CONVERT(VARCHAR(12),E.EmploymentStartDate,101), GETDATE())/12) END DESC

    ,CASE WHEN @OrderBy = 'OBE'
		AND @SortBy = 0 THEN OBETUser.DisplayUserName END ASC
	,CASE WHEN @OrderBy = 'OBE'
		AND @SortBy = 1 THEN OBETUser.DisplayUserName END DESC
    
	
   
	--ORDER BY OAM.OfferAcceptedStartDate DESC ---OAM.CreatedDate DESC--, OAM.ModifiedDate DESC
	OFFSET @firstRecord ROWS
	FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
	
	drop table #Temp_Employees  
		 
	SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

