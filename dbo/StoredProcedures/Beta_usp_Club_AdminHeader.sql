CREATE PROCEDURE [Beta_usp_Club_AdminHeader] 

/*
Author		: Haresh.
Created On	: 02/18/2020
Description	: Get detail of Admin Header...
Parameters	: 

Exec [Beta_usp_Club_AdminHeader] 1,4,'10/01/2021','12/30/2021',1,2419,0,NULL,NULL,2

*/
@CompanyID INT  = 0
,@Type INT = 1
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)=NULL--Nehal
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110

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

		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID
		
		
		SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)						
		SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))

		

		IF OBJECT_ID('tempdb..#TmpFinal') IS NOT NULL
			DROP TABLE #TmpFinal

		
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

	IF @RoleID <> 10
		BEGIN	
			SELECT RequirementID,UserID,ActionTaken,PositionsOpened,EmploymentProjectStatusMasterID,SubmissionStatus  
			INTO #TmpFinal FROM ( 
			SELECT SS.RequirementID,MS.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0 
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID		
				WHERE Ms.CompanyID = @CompanyID  		
					AND MS.ActionTaken=2 		
					AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
			UNION ALL --submisison
			SELECT SS.RequirementID,MS.UserID,MSAction.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus 
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3	AND MSAction.SelectionID = Ms.SelectionID
				WHERE Ms.CompanyID = @CompanyID 
					AND MS.ActionTaken=3 		
					AND MSAction.ActionTakenDate BETWEEN @StartDate AND @EndDate
			UNION ALL --shortlisted
				SELECT SS.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.ActionTaken = 4 AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate	
				 AND SS.CandidateID NOT IN
							 (
								 SELECT CandidateID
								 FROM CandidatePortal WITH (NOLOCK)
								 WHERE PortalNameID = 18
							 )				   
			UNION ALL --Interview
				SELECT SS.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
					AND Ms.ActionTaken = 5	
			UNION ALL --Interview Pending
				SELECT SS.RequirementID,MSAction.UserID,55 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
					AND Ms.ActionTaken = 5	
					AND IM.InterviewResultID = 1 				
					AND MS.ActionTaken>= 5 
					AND MS.ActionTaken NOT IN (8,9,10)	
			UNION ALL --Interview Completed
				SELECT SS.RequirementID,MSAction.UserID,56 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
				WHERE Ms.CompanyID = @CompanyID
					AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
					AND MS.ActionTaken>= 5 
					AND IM.InterviewResultID =3   
					AND MS.ActionTaken NOT IN (8,9,10)	
			UNION ALL -- Head count Billing
				SELECT S.RequirementID,MSAction.UserID,84 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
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

			UNION ALL --hired
				SELECT S.RequirementID,MSAction.UserID,MS.ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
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
					AND OAM.HiringStatusID = 2
					AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
			UNION ALL --in progress
				SELECT S.RequirementID,MSAction.UserID,77 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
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
					AND OAM.HiringStatusID = 1
					AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate
			UNION ALL -- InProgressOnBoarding 83
				SELECT S.RequirementID,MSAction.UserID,83 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0			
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
			
			UNION ALL --Not Hired
				SELECT S.RequirementID,MSAction.UserID,78 as ActionTaken,PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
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
			UNION ALL --Not Hired Due To Covid
				SELECT S.RequirementID,MSAction.UserID,79 ActionTaken,PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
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
					AND Oam.ReasonForNotHiredID=11

			UNION ALL --Concluded/terminate/due to covid Terminated
				SELECT S.RequirementID,MSAction.UserID,82 as ActionTaken,PositionsOpened=0,EPSD.EmploymentProjectStatusMasterID,SubmissionStatus=0
				FROM Selection S WITH (NOLOCK)
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
					INNER JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
					INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
					INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID		
					INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOATXN.EmploymentOATXNID
					LEFT JOIN (			
									SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
										ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
										FROM EmploymentEnd  WITH(NOLOCK)
								) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1					
					INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=EOATXN.EmploymentOATXNID
					INNER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				
				WHERE Ms.CompanyID = @CompanyID
					AND MS.ActionTaken=7		
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM.ClientID <> 110

			UNION ALL  --call count            
				
					SELECT RM.RequirementID,CCCT.UserID,15 as ActionTaken, PositionsOpened=0 ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
					FROM dbo.CandidateCallConversationTxn CCCT WITH (NOLOCK) 	
						INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = CCCT.CallConversationID
						INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = CCCT.CandidateID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = CCCT.RequirementID
					WHERE  CC.CompanyID = @CompanyID
						AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
						AND  TemplateID NOT IN(12,19)

			UNION ALL -- email sent count
				SELECT etc.RequirementID,ETC.UserID,16 as ActionTaken, PositionsOpened=0 ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM EmailToCandidate etc WITH (NOLOCK)
				INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
				LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=etc.RequirementID
				WHERE  etc.CompanyID = @CompanyID
					   AND etc.RequirementID>0
					   AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate
			UNION ALL --assign count
				SELECT RAT.RequirementID,RAT.UserID,17 as ActionTaken, PositionsOpened=0,EmploymentProjectStatusMasterID=0,SubmissionStatus=0
				FROM RequirementAssignTxn RAT WITH (NOLOCK)
					WHERE RAT.CompanyID = @CompanyID
					AND rat.IsRequirementAssignedActive = 1
					AND RAT.RequirementAssignDate BETWEEN @StartDate AND @EndDate
		
			UNION ALL --active req count
					SELECT distinct s.RequirementID,RAT.UserID,18 as ActionTaken,RM.PositionsOpened ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0--1 AS ForCountCheck  
					FROM Selection S WITH(NOLOCK)
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID			
						INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID AND rat.IsRequirementAssignedActive = 1
					WHERE MS.CompanyID=@CompanyID AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate
			UNION ALL -- active pos
				SELECT DISTINCT RM.RequirementID,RAT.UserID,19 as ActionTaken,RM.PositionsOpened,EmploymentProjectStatusMasterID=0 ,SubmissionStatus=0--2 AS ForCountCheck 
				FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID AND rat.IsRequirementAssignedActive = 1
				WHERE RM.CompanyID=@CompanyID				
					AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate					
			UNION ALL --Active Open Pos
				SELECT  distinct s.RequirementID,RAT.UserID,20 as ActionTaken,RM.PositionsOpened ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0--3 AS ForCountCheck
				FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID		
					INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID AND rat.IsRequirementAssignedActive = 1
				WHERE RM.CompanyID=@CompanyID				
					AND RM.RequirementID IN(
						SELECT s.RequirementID FROM Selection S WITH(NOLOCK)			
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
						WHERE MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate				
					)
			UNION ALL --Active Filed Pos
				SELECT distinct s.RequirementID,MS.UserID,21 as ActionTaken,RM.PositionsOpened ,EmploymentProjectStatusMasterID=0,SubmissionStatus=0--4 AS ForCountCheck
				FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
					LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID AND rat.IsRequirementAssignedActive = 1
				WHERE RM.CompanyID=@CompanyID
					AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate					
					) s

		

			SELECT 		
					Prospective=sum(CASE WHEN ActionTaken=2 THEN 1 ELSE 0 END)
					,ReadyToSubmit=sum(CASE WHEN ActionTaken=3 AND SubmissionStatus=1 THEN 1 ELSE 0 END)
					,Submission=sum(CASE WHEN ActionTaken=3 AND SubmissionStatus=2 THEN 1 ELSE 0 END)
					,Shortlisted=sum(CASE WHEN ActionTaken=4 THEN 1 ELSE 0 END)
					,Interview=sum(CASE WHEN ActionTaken=5 THEN 1 ELSE 0 END)
					,InterviewPending=sum(CASE WHEN ActionTaken=55 THEN 1 ELSE 0 END)
					,InterviewCompleted=sum(CASE WHEN ActionTaken=56 THEN 1 ELSE 0 END)
					,Hires=sum(CASE WHEN ActionTaken=7 THEN 1 ELSE 0 END)
					,InProgress=sum(CASE WHEN ActionTaken=77 THEN 1 ELSE 0 END)
					,InProgressOnBoarding=sum(CASE WHEN ActionTaken=83 THEN 1 ELSE 0 END)
					,HeadCountonBilling=sum(CASE WHEN ActionTaken=84 THEN 1 ELSE 0 END)

					,NotHired=sum(CASE WHEN ActionTaken=78 THEN 1 ELSE 0 END)
					,NotHiredDueToCovid=sum(CASE WHEN ActionTaken=79 THEN 1 ELSE 0 END)
		
					,Terminated=SUM(CASE WHEN ActionTaken=82 
						AND EmploymentProjectStatusMasterID NOT IN (1,10,11) 
						AND EmploymentProjectStatusMasterID = 8 THEN 1 ELSE 0 END)
					,TotalConcluded=sum(CASE WHEN ActionTaken=82 
						AND EmploymentProjectStatusMasterID NOT IN (1,10,11) THEN 1 ELSE 0 END)
					,Concluded=sum(CASE WHEN ActionTaken=82 
						AND EmploymentProjectStatusMasterID IN (2,3,4,5,6,7)
						THEN 1 ELSE 0 END)
					,ConvertToPermenent=sum(CASE WHEN ActionTaken=82 
						AND EmploymentProjectStatusMasterID IN (9)
						THEN 1 ELSE 0 END)
					,TerminateDueToCovid=sum(CASE WHEN ActionTaken=82 
						AND EmploymentProjectStatusMasterID=12
						THEN 1 ELSE 0 END)
		

					,Calls = sum(CASE WHEN ActionTaken=15 THEN 1 ELSE 0 END)
					,EmailSent = sum(CASE WHEN ActionTaken=16 THEN 1 ELSE 0 END)
					,ActualRequirementAssign = sum(CASE WHEN ActionTaken=17 THEN 1 ELSE 0 END)
		
					,RequirementCount=SUM(CASE WHEN ActionTaken = 17 THEN 1 ELSE 0 END)
					,ActiveRequirementCount=SUM(CASE WHEN ActionTaken = 18 THEN 1 ELSE 0 END)
					,OpenPos=(sum(CASE WHEN ActionTaken= 19 THEN cc.PositionsOpened ELSE 0 END)- ISNULL(sum( CASE WHEN ActionTaken= 21 THEN 1 ELSE 0 END),0))				
					,ActiveOpenPos=(SUM(CASE WHEN ActionTaken=18 THEN cc.PositionsOpened ELSE 0 END)- ISNULL(SUM(CASE WHEN ActionTaken=20 THEN 1 ELSE 0 END),0))
					,ActiveFiledPos=SUM(CASE WHEN ActionTaken=20 THEN 1 ELSE 0 END)
				FROM  #TmpFinal CC WITH(NOLOCK)
				INNER JOIN RequirementMaster RM with(nolock) ON RM.RequirementID=CC.RequirementID
				LEFT JOIN UserMaster UM  ON cc.UserID=UM.UserID
				LEFT JOIN RequirementUserTxn RT WITH(NOLOCK)
					ON RT.RequirementID=CC.RequirementID
				LEFT JOIN UserMaster AccountManager WITH(NOLOCK)
					ON AccountManager.UserID=RT.AccountManager
				LEFT JOIN UserMaster SDM WITH(NOLOCK)
					ON SDM.UserID=RT.SDMID
				LEFT JOIN UserMaster TeamLead WITH(NOLOCK)
					ON TeamLead.UserID=RT.TeamLead
				
				LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
				WHERE 
					(((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND  UM.UserID IN(SELECT UserID FROM @UserTemp) )
					)	
				AND CM.ClubID=ISNULL(@ClubID,CM.ClubID)
				AND ((@IsClient=0 AND 1 = 1) 
					OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
					)--Nehal
				DROP Table #TmpFinal			
		END
	ELSE IF @RoleID = 10
		BEGIN

			CREATE Table #ClientAccountRequirment(RequirementID int)		
			INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						Inner join CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND CM.ClubID=ISNULL(@ClubID,CM.ClubID)
					AND((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in (SELECT data FROM DBO.Split(@ClientIDs, ','))))--Nehal
					--AND (RM.ClientID IN (SELECT CASE WHEN @ClientIDs IS NOT NULL AND @ClientIDs <> '' AND @ClientIDs <> '""'
					--						THEN @ClientIDs
					--						ELSE RM.ClientID 
					--						END))--Nehal
					--AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate		
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID)))
					AND (RM.RequirementID IN (
								(
								SELECT RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) 
								INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
									 WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1)
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a  WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
									WHERE a.RequirementID = RM.RequirementID 
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
									WHERE a.RequirementID = RM.RequirementID 
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
									WHERE a.RequirementID = RM.RequirementID
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
									WHERE a.RequirementID = RM.RequirementID
									)
								)
			CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
			ON #ClientAccountRequirment ([RequirementID])				
	


			DECLARE @CurrentYear INT=DatePArt(Year,@StartDate) 
			DECLARE @CurrentMonth INT=DatePArt(Month,@StartDate) 
			DECLARE @CurrentDay INT=DatePArt(day,@StartDate) 
			DECLARE @MaxDay INT=DatePArt(day,@EndDate) 
			DECLARE @Calls INT,@EmailSent INT,@RequirementCount INT,@OpenPos INT,@ActiveReqCount int,@ActiveFiledPos int,@ActiveOpenPos int

		
		;with tmpReq as (
				SELECT s.RequirementID,1 AS ForCountCheck 
				FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.SelectionID=S.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
				INNER JOIN #ClientAccountRequirment CAR ON CAR.RequirementID=RM.RequirementID
				WHERE MS.CompanyID=@CompanyID AND MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate 
				GROUP BY s.RequirementID
			UNION ALL 
			SELECT RM.RequirementID,2 AS ForCountCheck
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #ClientAccountRequirment CAR ON CAR.RequirementID=RM.RequirementID
				WHERE RM.CompanyID=@CompanyID				
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate		
			UNION ALL 
				SELECT RM.RequirementID,3 AS ForCountCheck
				FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK)
						ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK)
						ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
					INNER JOIN #ClientAccountRequirment CAR ON CAR.RequirementID=RM.RequirementID
				WHERE RM.CompanyID=@CompanyID				
				AND RM.RequirementID IN(
					SELECT s.RequirementID FROM Selection S WITH(NOLOCK)
					INNER JOIN #ClientAccountRequirment CAR ON CAR.RequirementID=RM.RequirementID
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					WHERE MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate				
				)
			UNION ALL 
				SELECT RM.RequirementID, 4 AS ForCountCheck
				 FROM Selection S WITH(NOLOCK)
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK)
						ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
					INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK)
						ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
					INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
					INNER JOIN RequirementMaster RM WITH (NOLOCK)
						ON RM.RequirementID=S.RequirementID
				WHERE RM.CompanyID=@CompanyID
				AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate		
							
			)			
			--@RequirementCount INT,@OpenPos INT,@ActiveReqCount int,@ActiveFiledPos int,@ActiveOpenPos int
		SELECT @RequirementCount=SUM(CASE WHEN ForCountCheck= 2 THEN 1 ELSE 0 END)
				,@ActiveReqCount=SUM(CASE WHEN ForCountCheck= 1 THEN 1 ELSE 0 END)
				--,@FilledPos=ISNULL(sum(CASE WHEN ForCountCheck= 4 THEN 1 ELSE 0 END),0)
				,@OpenPos=(sum(CASE WHEN ForCountCheck= 2 THEN RMM.PositionsOpened ELSE 0 END)-
					ISNULL(sum( CASE WHEN ForCountCheck= 4 THEN 1 ELSE 0 END),0))				
				,@ActiveOpenPos=(SUM(CASE WHEN ForCountCheck=1 THEN RMM.PositionsOpened ELSE 0 END)-
					ISNULL(SUM(CASE WHEN ForCountCheck=3 THEN 1 ELSE 0 END),0))
				,@ActiveFiledPos=SUM(CASE WHEN ForCountCheck=3 THEN 1 ELSE 0 END)
				FROM tmpReq RM WITH (NOLOCK)
				INNER JOIN RequirementMaster RMM WITH (NOLOCK)
					ON RMM.RequirementID=RM.RequirementID					
				INNER JOIN #ClientAccountRequirment CAR ON CAR.RequirementID=RM.RequirementID

		SELECT 
				 Prospective=sum(x.Prospective)
				 ,ReadyToSubmit=SUM(x.ReadyToSubmit)
				 ,Submission=sum(x.Submission)
				 ,Shortlisted=sum(x.Shortlisted)
				 ,Interview=sum(x.Interview)
				 ,InterviewPending = sum(x.InterviewPending)
				 ,InterviewCompleted = SUM(x.InterviewCompleted)
				 ,InProgress = SUM(X.InProgress)
				 ,Hires=sum(x.Hired)
				 --,Hires1=sum(x.Hired1)
				 ,NotHired=sum(x.NotHired)
				 ,NotHiredDueToCovid=sum(x.NotHiredDueToCovid)
				 ,Terminated=sum(x.Terminated)
				 ,TotalConcluded=sum(x.TotalConcluded)
				 ,Concluded=sum(x.Concluded)
				 ,ConvertToPermenent=sum(x.ConvertToPermenent)
				 ,TerminateDueToCovid=sum(x.TerminateDueToCovid)
				 ,HeadCountonBilling=sum(x.HeadCountonBilling)
				 ,InProgressOnBoarding=sum(x.InProgressOnBoarding)

				 ,Calls=(SELECT Count(1)
							FROM EventsCalendar EC2 WITH(NOLOCK)
							Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
							Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
							INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID
							INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
							WHERE MS2.ActionTaken= 1 and MS2.Userid in (Select UserID from @UserTemp)
							--AND SS2.RequirementID = xs.RequirementID
							AND CAST(MS2.ActionTakenDate AS DATE)
												BETWEEN CAST(ISNULL(@StartDate, MS2.ActionTakenDate) AS DATE) 
												AND CAST(ISNULL(@EndDate, MS2.ActionTakenDate) AS DATE)
							)
				,EmailSent=sum(x.TotalSentEmails)
				,RequirementCount=@RequirementCount
				,ActiveRequirementCount=@ActiveReqCount
				,OpenPos=@OpenPos
				,ActiveOpenPos=@ActiveOpenPos


				 --,x.UserID
				 --,um.DisplayUserName
				-- ,CallSetBy=sum(x.TotalCallsSetBySA)
				 
				-- ,RemainingCalls=sum(x.TotalCallsSetBySA)-sum(x.CallsMadeByTRTL)
				-- ,Emails=sum(x.EmailSent)
				-- ,Assessment=sum(x.Assessment)
				 
				-- ,OfferReceived=sum(x.OfferReceived)
				--,TotalSentEmails = sum(x.TotalSentEmails)
				--,TotalReadEmails = sum(x.TotalReadEmails)
				--,TotalReply = sum(x.TotalReply)
				--,TotalCallSchedule =		(SELECT Count(1)
				--			FROM EventsCalendar EC2 WITH(NOLOCK)
				--			Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
				--			Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
				--			INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID
				--			INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
				--			WHERE MS2.ActionTaken= 1 and MS2.Userid in(x.Userid)
				--			--AND SS2.RequirementID = xs.RequirementID
				--			AND CAST(MS2.ActionTakenDate AS DATE)
				--								BETWEEN CAST(ISNULL(@StartDate, MS2.ActionTakenDate) AS DATE) 
				--								AND CAST(ISNULL(@EndDate, MS2.ActionTakenDate) AS DATE)
				--			),
				--TotalCallDone = sum (x.totalCallDone)	
			

				-- ,LM.LocationName
				-- ,DateOfJoining = (
				--	   SELECT TOP 1 UserActiveFromDate
				--	   FROM UserActiveFrom UAF WITH (NOLOCK)
				--	   WHERE UAF.UserID = X.UserID
				--	   )
	 FROM Selection s WITH (NOLOCK)
	 INNER JOIN (
		SELECT s.RequirementID
			,ms.ActionTakenDate
			,ms.ActionTaken
			,mf.MultipleSelectionID
			,mf.UserID
			,ms.SelectionID
			--,TotalCallsSetBySA = (
			--				SELECT COUNT(SubS.PriorityID)
			--					FROM Selection SubS WITH (NOLOCK) 								
			--				WHERE SubS.PriorityID = 1
			--					 AND SubS.CandidateID = S.CandidateID
			--					 AND SubS.RequirementID = S.RequirementID
			--			 )
			--,CallsMadeByTRTL = (
						--SELECT COUNT(DISTINCT cct.CandidateID)
						--		FROM CandidateCallConversationTxn cct WITH (NOLOCK)
						--			INNER JOIN Selection SubS WITH (NOLOCK) 
						--				ON SubS.CandidateID=cct.CandidateID
						--					AND SubS.RequirementID=cct.RequirementID
						--		WHERE SubS.PriorityID = 1
						--			AND SubS.RequirementID =S.RequirementID
						--			AND SubS.CandidateID=S.CandidateID	
						-- )
			--,EmailSent=(SELECT COUNT(etc.EmailToCandidateID)
   --         					FROM  EmailToCandidate etc WITH (NOLOCK) 
			--						INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK) 
			--							ON ETC.EmailToCandidateID = ECT.EmailToCandidateID
   --         						WHERE etc.UserID = mf.UserID
			--							AND etc.RequirementID=S.RequirementID
			--							AND ECT.CandidateID=S.CandidateID	
			--						)	
			--,Assessment=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
			--			WHERE mf.UserID=ms.UserID 
			--			and ms.SelectionID=s.SelectionID 
			--			AND CAST(ms.ActionTakenDate AS DATE)
			--				BETWEEN CAST(ISNULL(@StartDate, ms.ActionTakenDate) AS DATE) 
			--				AND CAST(ISNULL(@EndDate, ms.ActionTakenDate) AS DATE)						
			--			)
			,ReadyToSubmit=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
								INNER JOIN SubmissionTXN stxn WITH (NOLOCK) 
									ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
								INNER JOIN SubmissionMaster subm WITH (NOLOCK) 
									ON stxn.SubmissionID = subm.SubmissionID
						WHERE ms.SelectionID=mf.SelectionID 
							AND ms.ActionTaken=3 AND subm.SubmissionStatus=1
						)
			,Submission=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
								INNER JOIN SubmissionTXN stxn WITH (NOLOCK) 
									ON ms.MultipleSelectionID = stxn.MultipleSelectionID 
								INNER JOIN SubmissionMaster subm WITH (NOLOCK) 
									ON stxn.SubmissionID = subm.SubmissionID
						WHERE ms.SelectionID=mf.SelectionID 
							AND ms.ActionTaken>=3 AND subm.SubmissionStatus=2
						)
			,Prospective =(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken>=2 )
			,Shortlisted=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken>=4 )
			,Interview=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken>=5 )
			,InterviewPending = (SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN InterviewTxn IT WITH(NOLOCK) ON IT.MultipleSelectionID = ms.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IT.InterviewID = IM.InterviewID
											 WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
											AND ms.ActionTaken>=5
											AND IM.InterviewResultID = 1 				
											AND ms.ActionTaken NOT IN (8,9,10) 
			
			)
			,InterviewCompleted = (SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK) 
										INNER JOIN InterviewTxn IT WITH(NOLOCK) ON IT.MultipleSelectionID = ms.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IT.InterviewID = IM.InterviewID
											 WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
											AND ms.ActionTaken>=5
											AND IM.InterviewResultID = 3 				
											AND ms.ActionTaken NOT IN (8,9,10) 
			
			)
			,OfferReceived=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken in (6,7) )
			,Hired=(SELECT COUNT(0) FROM MultipleSelection ms WITH (NOLOCK)  WHERE ms.MultipleSelectionID=mf.MultipleSelectionID 
					and ms.ActionTaken=7 )
	

			,InProgress=  (CASE WHEN 
					Ms.actionTaken = 7
					AND OAM.HiringStatusID = 1
					AND OAM.CreatedDate BETWEEN  @StartDate AND @EndDate
				THEN  1  ELSE 0 END)						
			--,Hired1= (CASE WHEN 
			--		Ms.actionTaken = 7
			--		AND OAM.HiringStatusID = 2
			--		AND isnull(E.EmploymentStartDate,oam.OfferAcceptedStartDate)BETWEEN  @StartDate AND @EndDate					
					
			--	THEN 1 ELSE 0 END)
			 
			 ,NotHired=	 (CASE WHEN  
					Ms.actionTaken = 7
					AND OAM.HiringStatusID = 3
					AND isnull(oam.ModifiedDate,oam.CreatedDate)BETWEEN  @StartDate AND @EndDate											
				THEN 1 ELSE 0 END)
			,NotHiredDueToCovid= (CASE WHEN  
					Ms.actionTaken = 7
					AND OAM.HiringStatusID = 3
					AND isnull(oam.ModifiedDate,oam.CreatedDate)BETWEEN  @StartDate AND @EndDate					
					AND Oam.ReasonForNotHiredID=11
				THEN 1 ELSE 0 END)
			,Terminated= (CASE WHEN EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM5.ClientID <> 110
					AND EPSD.EmploymentProjectStatusMasterID = 8 THEN 1 ELSE 0 END)

			,TotalConcluded= (CASE WHEN 
					MS.ActionTaken=7
					AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM5.ClientID <> 110
				THEN 1 ELSE 0 END)	
			,Concluded= (CASE WHEN 
					MS.ActionTaken=7
					AND EPSD.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM5.ClientID <> 110
				THEN 1 ELSE 0 END)										
			,ConvertToPermenent= (CASE WHEN 
					EPSD.EmploymentProjectStatusMasterID  in (9)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM5.ClientID <> 110
				THEN 1 ELSE 0 END)		
			
			,TerminateDueToCovid= (CASE WHEN 
				 EPSD.EmploymentProjectStatusMasterID in (12)
					AND ISNULL(enddate.EEDate, E.ModifiedDate) BETWEEN  @StartDate AND @EndDate
					AND RM5.ClientID <> 110
				THEN 1 ELSE 0 END)		
			,HeadCountonBilling= (CASE WHEN 
						MS.ActionTaken=7  
						AND RM5.ClientID <> 110  
						AND OAM.HiringStatusID = 2  
						AND ((CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
							AND CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12))
							OR (CONVERT(VARCHAR(6),EmploymentStartDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@StartDate),12)
							AND CONVERT(VARCHAR(6),EmploymentStartDate,12) <= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)
							))
						AND ((CONVERT(VARCHAR(6),EEDate,12) >= CONVERT(VARCHAR(6),CONVERT(DATE,@EndDate),12)) 
						AND EPSD.EmploymentProjectStatusMasterID  not in (3))	

					
				THEN 1 ELSE 0 END)		 
			,InProgressOnBoarding = (CASE WHEN  
					Ms.actionTaken = 7 
					AND OAM.HiringStatusID = 1
				THEN 1 ELSE 0 END)	



				,TotalSentEmails =	(Select Count(1)  
							from EmailToCandidateTxn ECT5 WITH(NOLOCK)
							INNER JOIN EmailToCandidate EC5 WITH(NOLOCK) on ECT5.EmailToCandidateID = EC5.EmailToCandidateID
							where EC5.RequirementID = s.RequirementID and ECT5.CandidateID = S.CandidateID
							AND EC5.Userid = mf.Userid)
				--,TotalReadEmails = (Select Count(1) 
				--			from EmailToCandidateTxn ECT4 WITH(NOLOCK)
				--			INNER JOIN EmailToCandidate EC4 WITH(NOLOCK) on ECT4.EmailToCandidateID = EC4.EmailToCandidateID
				--			Left JOIN EmailToCandidateReadFlag ECR4 WITH(NOLOCK) ON ECT4.EmailToCandidateTxnID = ECR4.EmailToCandidateTxnID
				--			where EC4.RequirementID = S.RequirementID and ECT4.CandidateID = S.CandidateID
				--			and ECR4.EmailReadDate is not null 
				--			AND EC4.Userid = Mf.Userid),
				--TotalReply = (Select Count(1) as TotalReply
				--			from EmailSendReceiveTxn ESR3 WITH(NOLOCK)
				--			INNER JOIN EmailToCandidateTxn ETCT3 WITH(NOLOCK) ON ESR3.EmailToCandidateTxnID = ETCT3.EmailToCandidateTxnID
				--			INNER JOIN EmailToCandidate EC3 WITH(NOLOCK) ON EC3.EmailToCandidateID = ETCT3.EmailToCandidateID
				--			where  EC3.RequirementID = S.RequirementID   and ETCT3.CandidateID = S.CandidateID
				--			AND EC3.Userid = Mf.Userid)
				--,TotalCallDone =  
				--	(	SELECT top 1  case when exists(Select top 1 CandidateCallConversationDate from CandidateCallConversationTxn Where CandidateID = SS2.CandidateID and requirementID = SS2.requirementID 
				--						 )
				--			then 1  ELSE 0 END

				--			FROM EventsCalendar EC2 WITH(NOLOCK)
				--			Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
				--			Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
				--			INNER JOIN FollowUpTypeMaster FTM2 WITH(NOLOCK) ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID
				--			INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
				--			WHERE MS2.ActionTaken= 1 and MS2.Userid in(mf.Userid)
				--			AND CAST(MS2.ActionTakenDate AS DATE)
				--								BETWEEN CAST(ISNULL(@StartDate, MS2.ActionTakenDate) AS DATE) 
				--								AND CAST(ISNULL(@EndDate, MS2.ActionTakenDate) AS DATE)
				--											AND ss2.CandidateID = S.CandidateID AND SS2.RequirementID = S.RequirementID 
				--											)

			

		FROM Selection s WITH (NOLOCK) 
			INNER JOIN MultipleSelection ms  WITH (NOLOCK) ON ms.SelectionID=s.SelectionID
			INNER JOIN (
				SELECT msmax.MultipleSelectionID, 
								ms.SelectionID,
								ms.UserID,
								msmax.ActionTakenDate,
								msmax.ActionTaken
								FROM MultipleSelection MS WITH(nolock)
									INNER JOIN Selection s WITH(nolock) on s.SelectionID=ms.SelectionID
									INNER JOIN (
										SELECT SelectionID=MAX(selectionID)
										,MultipleSelectionID=MAX(MSmax.MultipleSelectionID)
										,ActionTakenDate=MAX(ActionTakenDate)
										,ActionTaken=MAX(MSmax.ActionTaken)
											From MultipleSelection MSmax WITH(NOLOCK)
												WHERE CAST(MSmax.ActionTakenDate AS DATE)
												BETWEEN CAST(ISNULL(@StartDate, MSmax.ActionTakenDate) AS DATE) 
												AND CAST(ISNULL(@EndDate, MSmax.ActionTakenDate) AS DATE)											
										GROUP BY SelectionID
									)msmax ON msmax.SelectionID=ms.SelectionID
									INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID
									WHERE Ms.CompanyID=@CompanyID
										AND RoleID IN(10,31,32)
										AND USM.IsActive = 1
										AND ((@UserIDs IS NULL AND 1 = 1)	
												OR (@UserIDs IS NOT NULL AND MS.UserID in (Select UserID from @UserTemp)))
										AND ms.ActionTaken=1
										
				)mf on mf.MultipleSelectionID=ms.MultipleSelectionID	
				--offeer
				LEFT JOIN MultipleSelection MOffer WITH(NOLOCK) ON MOffer.MultipleSelectionID=ms.MultipleSelectionID AND MOffer.ActionTaken=7
				LEFT JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.MultipleSelectionID=MOffer.MultipleSelectionID								
				LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = oTxn.OfferAcceptedTXNID		
				LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOATXN.EmploymentOATXNID
				LEFT JOIN (			
						SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
							ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
							FROM EmploymentEnd  WITH(NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND enddate.destrank = 1					
				LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID=EOATXN.EmploymentOATXNID
				LEFT JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID= EPSD.EmploymentProjectStatusMasterID
				LEFT JOIN RequirementMaster RM5 WITH(NOLOCK) ON rm5.RequirementID=s.RequirementID
				LEFT JOIN ClientMaster cm5 WITH(NOLOCK) ON CM5.ClientID = RM5.ClientID
					
			)x on  x.SelectionID=s.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
						ON rm.RequirementID=x.RequirementID
					INNER JOIN ClientMaster cm WITH(NOLOCK)
						ON CM.ClientID=RM.ClientID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
						ON JTM.JobTitleID=RM.JobTitleID
					inner join UserMaster um  WITH(NOLOCK)
						on um.UserID=x.UserID
					inner join LocationMaster LM WITH(NOLOCK) 
						ON LM.LocationID = um.LocationID
					Where	((@Inhouse>0 AND 1=1)
									OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
				 --GROUP BY x.UserID,um.DisplayUserName 
			DROP TABLE #ClientAccountRequirment
		END
		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

