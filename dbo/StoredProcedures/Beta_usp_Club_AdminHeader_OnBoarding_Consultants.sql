
CREATE PROCEDURE [Beta_usp_Club_AdminHeader_OnBoarding_Consultants] 
--===============================================
--	Author		:	Haresh Kyada
--	Created date:	03/09/2021
--	Description	:	List of On Boarding Candidate ...
--===============================================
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
,@OnBoardingFlag INT
,@StatusID INT=0
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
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
		
		
		DECLARE @HiringStatusID INT

		IF (@OnBoardingFlag = 1 OR @OnBoardingFlag = 2 OR @OnBoardingFlag=3)
			BEGIN
				SET @HiringStatusID = 1
			END
		ELSE IF (@OnBoardingFlag = 4)
			BEGIN
				SET @HiringStatusID =3
			END
		
		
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
			if(@HiringStatusID=1)
				BEGIN
					INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
					SELECT Ms.MultipleSelectionID,S.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM dbo.Selection AS S WITH (NOLOCK) INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID 
						INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
						INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
						INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID 
						INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
						INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=MSAction.UserID 
						WHERE SS.CompanyID=@CompanyID
							AND SS.ActionID = 7 
							AND Ms.actionTaken = 7 
							AND OAM.HiringStatusID = 1
				END	
			--ELSE if(@HiringStatusID=1)
			--	BEGIN
			--		INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
			--		SELECT Ms.MultipleSelectionID, S.RequirementID,MSAction.UserID,77 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
			--		FROM Selection S WITH (NOLOCK)
			--		INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			--		INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			--		INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
			--		INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			--		INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			--		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
			--		WHERE Ms.CompanyID = @CompanyID
			--			AND	SS.ActionID = 7
			--			AND Ms.actionTaken = 7
			--			AND OAM.HiringStatusID = @HiringStatusID
			--			AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate
			
			--	END
			--ELSE if(@HiringStatusID=3)
			--	BEGIN
			--		INSERT INTO @TmpFinal(MultipleSelectionID,RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus )
			--			SELECT Ms.MultipleSelectionID, S.RequirementID,MSAction.UserID,78.ActionTaken,PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
			--		FROM Selection S WITH (NOLOCK)
			--			INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			--			INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			--			INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
			--			INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			--			INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			--			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
			--		WHERE Ms.CompanyID = @CompanyID
			--			AND SS.ActionID = 7
			--			AND Ms.actionTaken = 7
			--			AND OAM.HiringStatusID = 3
			--			AND isnull(oam.ModifiedDate,oam.CreatedDate)BETWEEN  @StartDate AND @EndDate	
		
			--	END
		
		-----------   On Boarding Candidate Marge to Hired Candidate.On Boarding Status = 1
		 
			
					
		SELECT ROW_NUMBER() OVER (ORDER BY S.SelectionID) AS RecordNo
			,S.SelectionID
			,SS.ActionID
			,CM.CandidateID
			,CM.FirstName
			,CM.LastName
			,RM.RequirementID
			,RM.RequirementCode
			,JTM.JobTitleText
			,AM.DisplayUserName as 'AccountManager'
			,SDM.DisplayUserName AS ServiceDeliveryManager
			,BDMUM.DisplayUserName AS BDM
			,CONVERT(varchar(9),OAM.PayRateToCandidate) as 'PayRateToCandidate'
			,CONVERT(varchar(9),OAM.BillRateFromClient) as 'BillRateFromClient'
			,CL.ClientName
			,CCT.ClientContactName
			,OAM.Comment
			,OAM.OfferAcceptedStartDate
			,OAM.OfferAcceptedEndDate
			,OAM.OfferAcceptedID
			,OAT.OfferAcceptedTXNID
			,Cl.ClientAccountTypeID
			,count(1) over() AS TotalCount
			,OfferReceivedStartDate  = OAM.CreatedDate
			,OBSTxn.OnBoardingStatusID
			,OnBoardingStatusDate=OBSTxn.ModifiedDate
			,CL.BackGroundCheckUrl
			,CL.DrugTestCheckUrl 
			,OBET.UserID
			,OBETUM.DisplayUserName as OnBoardingExecutive
			,OBETST.OnBoardingStatusText 
			,CASE WHEN OBSTxn.OnBoardingStatusID =2 THEN 
				 (((DATEDIFF(dd, OAM.CreatedDate, GETDATE()) + 0)
			  -(DATEDIFF(wk, OAM.CreatedDate, GETDATE()) * 2)
			  -(CASE WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)
			  -(CASE WHEN DATENAME(dw, GETDATE()) = 'Saturday' THEN 1 ELSE 0 END))
			  - ISNULL(OnHoldTotalDay,0))
			WHEN OBSTxn.ModifiedDate IS NOT NULL THEN	
				(((DATEDIFF(dd, OAM.CreatedDate, OBSTxn.ModifiedDate) + 0)
			  -(DATEDIFF(wk, OAM.CreatedDate, OBSTxn.ModifiedDate) * 2)
			  -(CASE WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday' THEN 1 ELSE 0 END)
			  -(CASE WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday' THEN 1 ELSE 0 END))
			  - ISNULL(OnHoldTotalDay,0))
			  END AS DayToClear	,
			  JT.JobTypeID		,
		Flags.UnSubscribedSMS	
		FROM @TmpFinal CC 
			Inner join MultipleSelection MS WITH (NOLOCK) ON CC.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=Ms.SelectionID
			INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
			LEFT JOIN Beta_vw_Candidate_Flags Flags ON Flags.CandidateID=CM.CandidateID 
			INNER JOIN RequirementMaster RM with(nolock) ON RM.RequirementID=CC.RequirementID
			LEFT JOIN UserMaster UMsub  ON cc.UserID=UMsub.UserID

			INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
						
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
			LEFT JOIN UserMaster SDM WITH (NOLOCK) ON RUT.SDMID = SDM.UserID
			LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID
			LEFT JOIN UserMaster BDMUM WITH(NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID
			LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=RUT.TeamLead

			LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RM.RequirementID = RR.RequirementID
			INNER JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = RR.PayRateTypeID
			INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
			LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH(NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
			LEFT JOIN(
			SELECT OfferAcceptedID,ISNULL(ModifiedDate,CreatedDate) AS ModifiedDate,OnBoardingStatusID,
				ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate,CreatedDate) DESC)destrank
				FROM OnBoardingStatusTxn WITH(NOLOCK)
			)OBSTxn ON OBSTxn.OfferAcceptedID=OAM.OfferAcceptedID AND OBSTxn.destrank=1
			--query for subtract onhold days
			LEFT JOIN
			(			
				SELECT OnHoldTotalDay=ISNULL(SUM(OnHoldDays.OnHoldDayCnt),0)
					,OnHoldDays.OfferAcceptedID
				FROM ( SELECT OfferAcceptedID
						,CreatedDate=CONVERT(VARCHAR, CreatedDate, 110) 
						,ModifiedDate=CONVERT(VARCHAR, ModifiedDate, 110)
						,OnHoldDayCnt=((DATEDIFF(dd, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)
							  -(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)
							  -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday' THEN 1 ELSE 0 END)
							  -(CASE WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday' THEN 1 ELSE 0 END))
					FROM OnBoardingStatusTxn aa
					WHERE aa.OnBoardingStatusID=4
					GROUP BY OfferAcceptedID
						,CONVERT(VARCHAR, CreatedDate, 110)
						,CONVERT(VARCHAR, ModifiedDate, 110)
					) OnHoldDays 
				GROUP BY OnHoldDays.OfferAcceptedID
			)OnHold ON OnHold.OfferAcceptedID=OAM.OfferAcceptedID

			--end of onhold days subtract from dayto clear

			LEFT JOIN  OnBoardingExecutiveTxn OBET WITH(NOLOCK) ON  OBET.OfferAcceptedID = OAM.OfferAcceptedID
			LEFT JOIN  UserMaster OBETUM WITH(NOLOCK) ON  OBET.UserID = OBETUM.UserID
			LEFT JOIN  OnBoardingStatusMaster OBETST WITH(NOLOCK) ON  OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
			LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID			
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
		ORDER BY  OAM.CreatedDate desc
	
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

