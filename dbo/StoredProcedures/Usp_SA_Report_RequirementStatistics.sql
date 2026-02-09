   

CREATE PROCEDURE [dbo].[Usp_SA_Report_RequirementStatistics]     
 /*    
-- Author		: Brijesh Dixit
-- Updated On	: 10/04/2025 
-- Decription : Report summsry of Requirement Statistics...  /Replicated from SA
-- Parameters : Exec Usp_SA_Report_RequirementStatistics 1, 100, 0,0,'2010-07-01 00:00:00','2015-09-01 00:00:00',1,1,0  

-- Change History
--Sr.No		Updated date		Updated By		Description 
-- 1.		04/05/2022			Brijesh			Added @CurrentAll param to get all active record (without period)	
-- 2.		20/06/2022			Brijesh			date filter issue fixed line 377	
-- 3.		21/06/2022			Brijesh			date filter issue fixed line 377 :Reverted already working	
-- 4.		5 Aug 2022			Vaibhavi		dashboard and report count mismatch CAB 8102	
-- 5.		27/09/2022			Brijesh			date filter issue fixed cab 8437	
-- 6.		06/10/2022			Brijesh			for including columns as per SourcePros cab 8382	
-- 7.		19/02/2022			Brijesh			changing condition for column Ready to submit,submission, shortist, interview, not submitted, rejected, withdrawal	
-- 8.		16/06/2023			Brijesh			added detailed export functionality as per CAB 9555	
-- 9.		Jun 29 2023			Subathra		Add Job Status filter for CAB 9613	
-- 10.		Jul 04, 2023		Ravisha			for CAB 9555 bug fix	
-- 11.		17 Jul 2023			Brijesh			added country parameter for CAB 9698	
-- 12.		27-Jul-2023			Ravisha			added actiondate condition in interview,hired and offeraccepted count 
-- 13.		02-Aug-2023			Brijesh			        Added requirement location fiels, CAB 9755
-- 14.		11-Sep-2023			Brijesh			          CAB 9849 (changes for Candidate visibility feature)
-- 15.		12-Sep-2023			Brijesh			  Count mis-match related bug fixing ( commented AND OAM.ContractTypeID = 7 at 1293 and added AND RST.StatusID <> 7 at 1187)
-- 16.		27-Sep-2023			Brijesh			  CAB 9943 (Added Open date field)
-- 17.		03-Oct-2023			Brijesh			          CAB 9849 - changed checkcompanyrestriction function param



 */    
 @PageNo INT = 1    
 ,@PageSize INT = 20    
 ,@ClientID INT = 0   
 ,@ClientAccountID INT = 1 -- Added by Nehal     
 ,@StartDate DATETIME = NULL
 ,@EndDate DATETIME =   NULL

AS    
BEGIN    
 BEGIN TRY    
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
   SET NOCOUNT ON;    
       
  
  IF @PageSize IS NULL    
   SET @PageSize = 20    
    
  DECLARE @firstRecord INT, @TCount INT = 0    
   SET @firstRecord = (@pageNo - 1) * @pageSize      
       
    
  IF @StartDate IS NULL    
  BEGIN    
   SET @StartDate = dateadd(month, - 6, GETDATE())    
  END    
    
  IF @EndDate IS NULL    
  BEGIN    
   SET @EndDate = GETDATE()    
  END;    
         
             CREATE TABLE #TRequirementIDs
             (RequirementID   INT,
              Assessment      INT,
              Prospective     INT,
              ReadyToSubmit   INT,
              Submission      INT,
              Shortlisted     INT,
              Interview       INT,
              [OfferReceived] INT,
              [OfferAccepted] INT,
              Hired           INT,
              NotSubmitted    INT,
              Rejected        INT,
              Withdraw        INT,
              [Concluded]     INT
             )Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementID desc)  ;
             INSERT INTO #TRequirementIDs
             (RequirementID,
              Assessment,
              Prospective,
              ReadyToSubmit,
              Submission,
              Shortlisted,
              Interview,
              [OfferReceived],
              [OfferAccepted],
              Hired,
              NotSubmitted,
              Rejected,
              Withdraw,
              [Concluded]
             )
                SELECT S.RequirementID,
                           SUM(CASE
                                   WHEN Ms.ActionTaken = 1
                                   THEN 1
                                   ELSE 0
                               END) AS Assessment,
                           SUM(CASE
                                   WHEN Ms.ActionTaken = 2
                                   THEN 1
                                   ELSE 0
                END) AS Prospective,
                           SUM(CASE
                                   WHEN  Ms.ActionTaken = 3 
										AND SS.ActionID >= 3
                                        --AND SM.SubmissionStatus = 1
                                   THEN 1
                                   ELSE 0
                               END) AS ReadyToSubmit,
                           SUM(CASE
                                   WHEN Ms.ActionTaken = 3
                                        AND SS.ActionID >= 3
                                        AND SM.SubmissionStatus = 2
                                   THEN 1
                                   ELSE 0
                               END) AS Submission,
                           SUM(CASE
                                   WHEN MS.ActionTaken = 4
                                        AND SS.ActionID >= 4
                                        --AND (Ss.ActionID NOT IN(8, 9, 10))
                                   THEN 1
                                   ELSE 0
                               END) AS Shortlisted,
                           SUM(CASE
                                   WHEN SS.ActionID >= 5
                                        AND MS.ActionTaken = 5                                        
										--AND SS.ActionID NOT IN(8, 10) 
										--OR SS.ActionID IN (9)
							   AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) OR 
									 (CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate))
                                   THEN 1
                                   ELSE 0
                               END) AS Interview,
                           SUM(CASE
                                   WHEN MS.ActionTaken = 6
									AND  SS.ActionID >= 6
                                        --AND (Ss.ActionID NOT IN(8, 9, 10))
                                   THEN 1
                                   ELSE 0
                               END) AS [OfferReceived],
                           SUM(CASE
                                   WHEN SS.ActionID >= 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 1
                                        AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate
										
                                   THEN 1
                                   ELSE 0
                               END) AS [OfferAccepted],
                           SUM(CASE
                                   WHEN SS.ActionID >= 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 2
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
									THEN 1
                                   ELSE 0
                               END) AS [Hired],
                           SUM(CASE
                                   WHEN SS.ActionID >= 8
                                        AND MS.ActionTaken = 8
                                   THEN 1
                                   ELSE 0
                               END) AS NotSubmitted,
                           SUM(CASE
                                   WHEN SS.ActionID >= 9
                                        AND MS.ActionTaken = 9
                                   THEN 1
                                   ELSE 0
          END) AS Rejected,
                           SUM(CASE
                                   WHEN SS.ActionID >= 10
                                    AND MS.ActionTaken = 10
                                   THEN 1
                                   ELSE 0
                               END) AS Withdraw,
                           SUM(CASE
                                   WHEN SS.ActionID = 7
                                        AND Ms.actionTaken = 7
                                        AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11)
										AND (CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) OR 
										(CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate)
                                   THEN 1
                                   ELSE 0
                               END) AS [Concluded]
                    FROM dbo.Selection AS S WITH (NOLOCK)
                         INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                         INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                         LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                         LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                         LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                         LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                         LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
                         LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                         LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                         LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						 INNER JOIN RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
						  LEFT JOIN vw_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID
                    WHERE  ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)
                          OR (SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
                          OR (SS.ActionID >= 5
                              AND MS.ActionTaken = 5
                    AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)
                         OR (SS.ActionID = 7
                        AND Ms.actionTaken = 7
                             AND OAM.HiringStatusID = 2
                             AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate)
							 ) AND SS.CompanyID = 14
					GROUP BY S.RequirementID;

		Insert into #TRequirementIDs(RequirementID,
              Assessment,
              Prospective,
              ReadyToSubmit,
              Submission,
              Shortlisted,
              Interview,
              [OfferReceived],
              [OfferAccepted],
           Hired,
              NotSubmitted,
              Rejected,
              Withdraw,
              [Concluded]
      )
		 SELECT RM.requirementID,  
				  0 as Assessment,
				  0 as Prospective,
				  0 as ReadyToSubmit,
				  0 as Submission,
				  0 as Shortlisted,
				  0 as Interview,
				  0 as OfferReceived,
				  0 as OfferAccepted,
				  0 as Hired,
				  0 as NotSubmitted,
				  0 as Rejected,
				  0 as Withdraw,
				  0 as Concluded 
			 FROM RequirementMaster RM WITH(NOLOCK)
			 LEFT JOIN vw_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID=RM.RequirementID
			 WHERE RM.CompanyID = 14 AND CAST(RM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate 		
			 AND NOT EXISTS (select requirementID FROM #TRequirementIDs WHERE RequirementID=RM.requirementID)
			 
        
   Select @TCount = Count(1) from #TRequirementIDs  T     
       INNER JOIN  RequirementMaster RM WITH(NOLOCK) on T.RequirementID = RM.RequirementID     
    LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID    
    LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID    
    LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID -- added for 9613    
    LEFT OUTER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID -- added for 9613    
     Where (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      ) AND RM.CompanyID = 14    
       and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))   
	   
    
    BEGIN    
	-----------------------------------------------------------------Requirement Statistics------------------------------------------------------------------------------------------
	 SELECT DISTINCT TM.RequirementID
					,CM.ClientName AS [Client Name]
					,RM.RequirementCode    AS [Requirement Code]
					,isnull(VRL.City,'') as [City Name]
					 ,isnull(VRL.[StateName],'') as [State Name]
					 ,'--' AS [Region Name]  
					,CONVERT(VARCHAR(10),ISNULL(RD.CreatedDate, RM.CreatedDate),101) AS [Created Date]  
					,ISNULL(CONVERT(VARCHAR(10),RM.RequirementOpenDate,101),'--') AS [Open Date]   
					,[Created Time] = CONVERT(VARCHAR(8),ISNULL(RD.CreatedDate, RM.CreatedDate),108)
					 ,RM.PositionsOpened    AS Positions
					,RM.Slots 
					 ,RR.BillRateFromClient AS [BillRate From Client]   
					,RR.PayRateToCandidate  AS [PayRate To Candidate]
					,PRM.PayRateTypeText AS [PayRate Type]   
					 ,JTM.JobTitleText   as [Job Title] 
					 ,[Job Location] = COALESCE(VRL.City+', ', '')+COALESCE(VRL.StateShortName+', ', '')+ISNULL(VRL.CountryShortName, '')
					 ,DM.DepartmentName AS [Category]
					,CCM.CategoryName    AS [Client Category]
					 , '--' AS [Industry Name]
					 ,'--' AS [MSP Name]
					  , CPM.ClientPortalName  AS VMS	   
					,SM.StatusName  AS [Status]  
    				,UAM.DisplayUserName    AS [Account Manager]
					,'--' AS [Service Delivery Manager]
					,'--' AS [BDM]
					,UTL.DisplayUserName   AS [Team Lead]
					,[VM Manager] = CCT.ClientContactName   
					,Assessment
					,Prospective
					,ReadyToSubmit AS [Ready To Submit]    
					,Submission
					,Shortlisted
					,Interview
					,[OfferReceived] AS [Offer Received]
					,OfferAccepted As [Offer Accepted]
					,[Hired]
					,Concluded
					,[NotSubmitted] AS [Not Submitted]
					,[Rejected]
					,[Withdraw]	  
					,(    
					 SELECT count(0)    
					 FROM EmailReceiveFromSvcRequirement WITH(NOLOCK)    
					 WHERE RequirementID = RM.RequirementID    
					 ) AS InBox    
					,(    
					 SELECT count(0)    
					 FROM EmailToCandidate WITH(NOLOCK)    
					 WHERE RequirementID = RM.RequirementID    
					 ) AS OutBox   
					--,Replace(Replace(JTM.JobTitleText,char(13),space(1)),char(9),'') JobTitleText ---     
					,(    
					 SELECT Count(0)    
					 FROM CandidateCallConversationTxn WITH(NOLOCK)    
					 WHERE RequirementID = RM.RequirementID    
					 ) AS [Call Count] 
					,'--' AS [Priority Category]
					,'--' AS [Club Name]
					 ,Recruiters = stuff(    
					 (    
					 select ',' +   UAR.DisplayUserName     
					FROM RequirementAssignTxn Recruiter WITH (NOLOCK)    
					INNER JOIN UserMaster UAR WITH (NOLOCK) ON Recruiter.UserID= UAR.UserID 
					INNER JOIN (  
          SELECT   userid, uct.companyid  
          FROM     usercompanytxn uct WITH (nolock)  
          WHERE    companyid = 14  
          GROUP BY userid, companyid ) uct  ON uct.userid = UAR.userid

					INNER JOIN RoleMaster RoleM WITH (NOLOCK) ON RoleM.RoleID = UAR.RoleID    
					WHERE Recruiter.IsRequirementAssignedActive =1 and  Recruiter.RequirementID = RM.RequirementID     
					 and UAR.isactive = 1 and RoleM.CompanyUserTypeID = 1 
					 FOR XML PATH ('')), 1, 1, '') 
					,CASE     
					 WHEN PositionsOpened = 0    
					  OR PositionsOpened IS NULL    
					  THEN CASE 
					    WHEN Slots = 0    
					     OR Slots IS NULL    
					     THEN 0    
					    ELSE Slots    
					    END    
					 ELSE CASE     
					   WHEN Slots = 0 
					    OR Slots IS NULL    
					    THEN PositionsOpened    
					   ELSE (PositionsOpened * Slots)    
					   END    
					 END AS TotalPS           
					,@TCount as TotalCount  
     FROM #TRequirementIDs TM    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID 
     LEFT JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID    
     LEFT JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = RM.RequirementID    
     LEFT OUTER JOIN RequirementRate RR WITH(NOLOCK) ON RR.RequirementID = RM.RequirementID --Added by Nehal 11042016    
     LEFT OUTER JOIN PayRateTypeMaster PRM WITH(NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID--Added by Nehal 11042016    
     LEFT OUTER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager    
     LEFT OUTER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead    
     LEFT OUTER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID    
     LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID    
     LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID    
     LEFT OUTER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID    
     --LEFT OUTER JOIN RequirementDates RD WITH(NOLOCK) ON Rm.RequirementID = Rd.RequirementID    
     LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID    
     LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID    
     --left join RequirementLocation rl WITH(NOLOCK) on rl.RequirementID=RM.RequirementID    
     --left join AddressMaster ram WITH(NOLOCK) on ram.AddressID=rl.AddressID    
     --left join ZIPCodeMaster rzm WITH(NOLOCK)  on rzm.ZIPCodeID=ram.ZIPCodeID    
     --left join CityMaster rcm WITH(NOLOCK)  on rcm.CityID=rzm.CityID    
     --left join StateMaster stateMst WITH(NOLOCK) on rcm.StateID=stateMst.StateID     
      --Added for CAB 8382 by Ravisha on 04/10/2022    
	 LEFT JOIN vw_RequirementLocation VRL WITH (NOLOCK) ON VRL.RequirementID=RM.RequirementID   
     LEFT JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID      
     LEFT JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID    
     LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON DM.DepartmentID = RM.DepartmentID    
     LEFT JOIN FinanceSourceProsClientMapping Cmap WITH(NOLOCK) ON Cmap.ClientID = CM.ClientID    
     LEFT JOIN FinanceClientMaster FinCl WITH(NOLOCK) ON FinCl.FinanceClientID = CMap.FinanceClientID    
     LEFT JOIN ClientPortalMaster CPM WITH(NOLOCK) ON CPM.ClientPortalID = FinCl.ClientPortalID       
     --end of change for CAB 8382 by Ravisha on 04/10/2022         
     WHERE     
      (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      ) AND RM.CompanyID = 14    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))  
	   
    ORDER BY  TM.RequirementID  DESC    
    --Option(Recompile);  
	 --------------------------------------------------------------Requirement statistics end-----------------------------------------------------------------------------------------
     ---------------------------------------------------------------- Submission ----------------------------------------------------------------------------------------------------    
	         SELECT DISTINCT RM.RequirementID,    
                   RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code], 
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(CM.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position,
					ISNULL(NULLIF(CONCAT(CAM.FirstName, ' ', NULLIF(CONCAT(CAM.LastName, ' '), ' ')), ''), CAM.Email) Candidate,   
                    FORMAT(SU.SubmissionDate,'MM/dd/yyyy') AS [Submission Date],   
					'--' AS [Interview Date], 
					[Hiring Manager] = STUFF(    
                                          (    
                                              SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID     
                                 FOR XML PATH('')    
                                          ), 1, 1, ''),
					Department = ISNULL( STUFF(    
                                          (    
                                              SELECT  ', '+ DM.DepartmentName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                  WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
                                              FOR XML PATH('')    
                                        ), 1, 1, ''),'--'),   
             COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location,
			 ' ' AS [Site Tour Date],
			 FORMAT(RM.CreatedDate, 'MM/dd/yyyy') AS [Job Creation Date],  
			 ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
			  FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],
			  FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
			  SubCom.SubmissionComment AS [Summary Notes],
			   CASE WHEN SM.SubmissionStatus = 1 THEN 'Pending'
					WHEN SM.SubmissionStatus = 2 THEN 'Submitted'
				END AS [Submission Status]
                  --  ISNULL(CM.CategoryID, 0) AS CategoryID,          
                   -- client.ClientID,    
                    --ISNULL(client.ClientName, '') AS ClientName  
            FROM MultipleSelection AS MS WITH (NOLOCK)    
           INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID   
		   INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID     
           INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID    
           INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID    
           LEFT OUTER JOIN SubmissionByUser SU WITH (NOLOCK) ON SU.SubmissionID = SM.SubmissionID    
           LEFT JOIN SubmissionComment SubCom WITH(NOLOCK) ON SubCom.SubmissionID = SM.SubmissionID    
           INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID         
           INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
           INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
           INNER JOIN CandidateMaster CAM WITH (NOLOCK) ON S.CandidateID = CAM.CandidateID    
           LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
           INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
           INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
           LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
           LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
           LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
           INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID    
           LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
           LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
           LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
           WHERE MS.ActionTaken >= 3    
            AND SM.SubmissionStatus = 2     
			AND SS.CompanyID = 14
           AND CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate      
            AND  S.RequirementID = TM.RequirementID 
            AND NOT EXISTS (    
              SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)   
               WHERE a1.CandidateID = S.CandidateID)    
          AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   AND NOT EXISTS (    
               SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = S.CandidateID)  
    
    
--------------------------------------------------------------- SUBMISSION END ------------------------------------------------------------------------------------------------    
--------------------------------------------------------------- INTERVIEWS ------------------------------------------------------------------------------------------------    
    
              
             SELECT DISTINCT RM.RequirementID,    
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(CM.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 		
					 ISNULL(NULLIF(CONCAT(CAM.FirstName, ' ', NULLIF(CONCAT(CAM.LastName, ' '), ' ')), ''), CAM.Email) AS Candidate,
                       [Submission Date] =    
             (   
          SELECT TOP 1 FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
             ),
			  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy') AS [Interview Date],  
                    
    [Hiring Manager]=STUFF(    
                                          (    
                                              SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                   FOR XML PATH('')    
                          ), 1, 1, ''),        
     
     DepartmentName=ISNULL( STUFF(    
                                          (    
                                              SELECT  ', '+ DM.DepartmentName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID   
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),    
	COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location,
	 [Site Tour Date] = '',
	FORMAT(RM.CreatedDate,'MM/dd/yyyy') AS [Job Creation Date],  
	ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],  
                    client.ClientID,    
                    ISNULL(client.ClientName, '') AS ClientName,   
                    FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date]    ,
                    FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
					 INotes.Notes
					
     FROM InterviewMaster IM WITH (NOLOCK)    
      INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID    
      INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
      INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID    
      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
      INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
      INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
      INNER JOIN CandidateMaster CAM WITH (NOLOCK) ON S.CandidateID = CAM.CandidateID    
      LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
      INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
      INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
      LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
      LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
      LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
      INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID    
      LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
      LEFT JOIN InterviewNotes INotes WITH(NOLOCK) ON INotes.InterviewID = IM.InterviewID    
      LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
      WHERE SS.ActionID >= 5
                              AND MS.ActionTaken = 5
							  AND SS.CompanyID = 14
                             -- AND SS.ActionID NOT IN(8, 10) 
      AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) OR 
	  (CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)) --Brijesh, 9174    
      AND S.RequirementID = TM.RequirementID    
      AND NOT EXISTS (   
     SELECT CandidateID    
              FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = S.CandidateID) AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   AND NOT EXISTS (    
               SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = S.CandidateID)  
             
--------------------------------------------------------------- INTERVIEWS END ------------------------------------------------------------------------------------------------    
--------------------------------------------------------------- ONBOARDING START ------------------------------------------------------------------------------------------------    
             SELECT DISTINCT MS.MultipleSelectionID,    
                    RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(Cam.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 	
					 ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS Candidate,
					 [Submission Date] =    
             (    
                 SELECT TOP 1 FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
			 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
			 INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
             ),    
			  [Interview Date] =
        (
           SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')
                 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID 
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                
                 WHERE MS1.SelectionID = S.SelectionID
                       AND MS1.ActionTaken = 5                       
             ),                   
    [Hiring Manager] = STUFF(    
                                          (    
                                              SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
		INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
		WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, '')    
					,  Department=ISNULL( STUFF(    
                                          (    
                   SELECT  ', '+ISNULL(DM.DepartmentName,'--')    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),  

					 COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location, 
                  
					  [Site Tour Date] = '',      
                    FORMAT(RM.CreatedDate,'MM/dd/yyyy') AS [Job Created Date],  
					FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy') AS [Open Date],  
					 FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date] ,  
                    FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
                    FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
                    client.ClientID,    
                    ISNULL(client.ClientName, '') AS ClientName,    
                       
              DrugCheckCompletionDate =  FORMAT(dget.EndDate,'MM/dd/yyyy'),    
                    BackgroundcheckCompletionDate =  FORMAT(hbgcet.EndDate,'MM/dd/yyyy') ,
                  
                    FingerPrintInitatedDate =  (SELECT DISTINCT TOP 1
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE  FORMAT(CAST(MIN(OCD.StartDate) AS DATE),'MM/dd/yyyy') END                    
             FROM OnboardingCheckList OC WITH (NOLOCK)
          INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) ON OCM.OnboardingCheckListMasterID = OC.OnboardingCheckListID
                 -- INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
                  INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) ON OC.OnboardingCheckListID = OCD.CheckListMasterId              
                                                                                     AND ocd.OfferAcceptedID = OAM.OfferAcceptedID
             WHERE OC.IsActive = 1 and REPLACE(OC.OnboardingCheckListName, ' ', '') like '%FingerPrint%' and OCD.StartDate IS NOT NULL GROUP BY OfferAcceptedID),    
                     
                    VCIF = (SELECT DISTINCT TOP 1
                    CASE WHEN OfferAcceptedID = 0 THEN NULL ELSE FORMAT(CAST(MIN(OCD.StartDate) AS DATE),'MM/dd/yyyy') END
					--OAM.CreatedDate AS OfferDate                   
             FROM OnboardingCheckList OC WITH (NOLOCK)
                  INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) ON OCM.OnboardingCheckListMasterID = OC.OnboardingCheckListID
                 -- INNER JOIN ClientMaster CM WITH (NOLOCK) ON Cm.ClientID = OCM.ClientID
                  INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) ON OC.OnboardingCheckListID = OCD.CheckListMasterId                              
                                                                                     AND ocd.OfferAcceptedID = OAM.OfferAcceptedID
             WHERE OC.IsActive = 1 and REPLACE(OC.OnboardingCheckListName, ' ', '') like '%VCIF%' and OCD.StartDate IS NOT NULL GROUP BY OfferAcceptedID)
         FROM dbo.Selection AS S WITH (NOLOCK)    
      INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
	  INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
	  INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
      LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
      INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
      INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
      LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
      LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
      LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
      INNER JOIN CategoryMaster cam WITH (NOLOCK) ON RM.CategoryID = cam.CategoryID    
      LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
      inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
      LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
	   LEFT JOIN HiringBackgroundAndDrugCheck hbgc WITH (NOLOCK) ON hbgc.OfferAcceptedID = OAM.OfferAcceptedID
				  LEFT JOIN HiringBackgroundAndDrugCheckEndTxn hbgcet WITH (NOLOCK) ON hbgcet.BackgroundAndDrugCheckID = hbgc.BackgroundAndDrugCheckID 
				  LEFT JOIN DrugTest dt WITH (NOLOCK) ON hbgc.BackgroundAndDrugCheckID = dt.BackgroundAndDrugCheckID
			      LEFT JOIN DrugTestEndTxn dget WITH (NOLOCK) ON dget.DrugTestID = dt.DrugTestID
      WHERE  SS.ActionID = 7    
                   AND Ms.actionTaken = 7    
               AND OAM.HiringStatusID = 1  
			   AND SS.CompanyID = 14
		AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) OR 
	  (CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate))    
      AND S.RequirementID = RM.RequirementID    
      AND NOT EXISTS (    
           SELECT  CandidateID 
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)    
              WHERE a1.CandidateID = S.CandidateID) AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))   
	 
 
 --exec [USP_Export_OnboardingDynamic] NULL,@EndDate,0,0
     
---------------------------------------------------------------ONBOARDING END ------------------------------------------------------------------------------------------------    
--------------------------------------------------------------- HIRED START ------------------------------------------------------------------------------------------------    
             SELECT DISTINCT 
			 RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(Cam.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 
					 ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS Candidate,
			     [Submission Date] =    
             (    
                 SELECT  FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
             )
			 , [Interview Date] =
        (
           SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')
                 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID 
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                
                 WHERE MS1.SelectionID = S.SelectionID
                       AND MS1.ActionTaken = 5                       
             ),
			 [Hiring Manager]=STUFF(    
                                          (    
                                              SELECT  ', '+CHMM.ClientHiringManagerName    
                                               
                                       FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),  
				Department=ISNULL(STUFF(    
                                          (    
SELECT  ', '+ISNULL(DM.DepartmentName,'--')    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),       
                    COALESCE(ReqLocation.City+', ', '')+COALESCE(ReqLocation.StateShortName+' ', '')+ISNULL(ReqLocation.ZIPCode, '') AS Location,    
                    [Site Tour Date]= '',  
					FORMAT(RM.CreatedDate,'MM/dd/yyyy') as [Job Creation Date],  
					ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
					FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],
					FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
					FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
                    [Employment Start Date] = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) ,'MM/dd/yyyy'),
                    [Employment End Date] = convert(varchar(12),enddate.EEDate,101),
					EPSM.EmploymentProjectStatusText AS [Project Status] ,
					[Hiring Status] = hsm.HiringStatusText 
					
        FROM dbo.Selection AS S WITH (NOLOCK)    
        INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
        INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
        INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
		INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID   
        INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
                       INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
                       INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
                       INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
                       LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
                       INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
         LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                       INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
                       LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                       LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
                       LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
                       INNER JOIN CategoryMaster cam WITH (NOLOCK) ON RM.CategoryID = cam.CategoryID    
                       LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
        inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
        INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
        LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
				LEFT JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) 
									ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID  
									
        LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
  LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID   
	  LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID 
        WHERE SS.ActionID = 7    
         AND Ms.actionTaken = 7    
         AND OAM.HiringStatusID = 2 
		 AND SS.CompanyID = 14
        AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) OR
		  CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate)   
         AND  S.RequirementID = RM.RequirementID AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))  
    
--------------------------------------------------------------- HIRED END ------------------------------------------------------------------------------------------------    
---------------------------------------------------------------REJECTED START ------------------------------------------------------------------------------------------------        
       SELECT DISTINCT  RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(CM.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 					 
					 ISNULL(NULLIF(CONCAT(CAM.FirstName, ' ', NULLIF(CONCAT(CAM.LastName, ' '), ' ')), ''), CAM.Email) AS Candidate, 
					  [Submission Date] =    
             (    
                 SELECT TOP 1 FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
              AND Sm.SubmissionStatus = 2    
             ),     
     [Interview Date] =    
             (    
                 SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')    
                 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)    
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID     
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 5                           
             ),    
					
    [Hiring Manager]=STUFF(    
                   (    
  SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
               WHERE RM.RequirementID = RHMT.RequirementID    
                                             FOR XML PATH('')    
                    ), 1, 1, ''),         
                     
     Department=ISNULL( STUFF(    
                        (    
                                              SELECT  ', '+ DM.DepartmentName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),  
			COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location,    
                  [Site Tour Date] = '', 
				  FORMAT(RM.CreatedDate,'MM/dd/yyyy') AS [Job Created Date], 
				  ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
					 FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date] ,  
                    FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date]
     FROM dbo.Selection AS S WITH (NOLOCK)    
           INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
           INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
           INNER JOIN DBO.RejectedMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID    
           INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
                                   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
                                   INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
                                   INNER JOIN CandidateMaster CAM WITH (NOLOCK) ON S.CandidateID = CAM.CandidateID    
                                   LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
                                   INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                                   INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
                      LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                              LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
                                   LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
                                   INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID    
                     LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
           INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
            LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
          WHERE CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate     
           AND SS.ActionID =  9 and MS.ActionTaken >= 9  
		   AND SS.CompanyID = 14
           AND NOT EXISTS (    
            SELECT CandidateID    
            FROM vw_FlagCandidateList a1 WITH(NOLOCK)   
            WHERE a1.CandidateID = S.CandidateID) AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   AND NOT EXISTS (    
               SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = S.CandidateID)  
    
    
---------------------------------------------------------------REJETED START ------------------------------------------------------------------------------------------------     
--------------------------------------------------------------- DIRECT HIRED START ------------------------------------------------------------------------------------------------    
    
             SELECT DISTINCT  RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(Cam.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 		
					 ISNULL(NULLIF(CONCAT(Cm.FirstName, ' ', NULLIF(CONCAT(Cm.LastName, ' '), ' ')), ''), Cm.Email)  AS Candidate, 
					 [Submission Date] =  (    
                 SELECT  FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
           INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
              INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
      WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
             ), 
			   [Interview Date] =
        (
           SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')
                 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID 
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                
   WHERE MS1.SelectionID = S.SelectionID
                       AND MS1.ActionTaken = 5                       
             ),                 
                       
    [Hiring Manager]=STUFF(    
                                          (    
                                       SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                      FOR XML PATH('')    
                                          ), 1, 1, ''),    
                  
               
     Department=ISNULL( STUFF(    
                                          (    
                                              SELECT  ', '+ISNULL(DM.DepartmentName,'--')    
                                       
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
           LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),     
			  COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location,
			 [Site Tour Date] = '',         
           EmploymentStartDate = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate), 'MM/dd/yyyy'),    
         FORMAT(RM.CreatedDate,'MM/dd/yyyy') AS [Job Creation Date],  
		 ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
					 FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date] ,  
                    FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
	FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
                    [Employment Start Date] = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) ,'MM/dd/yyyy'),
                    [Employment End Date] = convert(varchar(12),enddate.EEDate,101),
					EPSM.EmploymentProjectStatusText AS [Project Status] ,
					[Hiring Status] = hsm.HiringStatusText
					
     FROM dbo.Selection AS S WITH (NOLOCK)    
        INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
        INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
        INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
		INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
        inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
        INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
        LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
		LEFT JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
        LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
           INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
                 INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
               INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
			     INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
                 INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
                 LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
                 INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
        LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                 INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                 LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
              LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
                 INNER JOIN CategoryMaster CAM WITH (NOLOCK) ON RM.CategoryID = CAM.CategoryID    
                 LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
         LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
	   LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID 
       WHERE SS.ActionID = 7 AND OAM.ContractTypeID = 7 AND EPSD.EmploymentProjectStatusMasterID IN (11)    
	   AND SS.CompanyID = 14
        AND Ms.actionTaken = 7 AND RST.StatusID <> 7 AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) 
		OR (CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate))
        AND  S.RequirementID = RM.RequirementID AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
    OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   --AND NOT EXISTS (    
    --           SELECT CandidateID    
    --           FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
    --           WHERE a1.CandidateID = S.CandidateID)  
    
 ------------------------------------------------------------------- DIRECT HIRED END ------------------------------------------------------------------------------------------------    
 --------------------------------------------------------------- CONVERTED TO HIRE START ------------------------------------------------------------------------------------------------    
    
             SELECT DISTINCT  RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(Cam.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 
					 ISNULL(NULLIF(CONCAT(Cm.FirstName, ' ', NULLIF(CONCAT(Cm.LastName, ' '), ' ')), ''), Cm.Email) AS Candidate, 
			     [Submission Date] =   (    
                 SELECT  FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = S.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
      )
			 , [Interview Date] =
         (
           SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')
                 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID 
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                
                 WHERE MS1.SelectionID = S.SelectionID
                       AND MS1.ActionTaken = 5                       
             ),
			 [Hiring Manager]=STUFF( ( SELECT  ', '+CHMM.ClientHiringManagerName  
										 FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
										 WHERE RM.RequirementID = RHMT.RequirementID    
										 FOR XML PATH('')    
                                          ), 1, 1, ''),  
				Department=ISNULL( STUFF(    
										(    
                                              SELECT  ', '+ISNULL(DM.DepartmentName,'--')    
       
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
												LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                          ), 1, 1, ''),'--'),       
                 COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '')  AS Location,    
                    [Site Tour Date]= '',  
					FORMAT(RM.CreatedDate,'MM/dd/yyyy') as [Job Creation Date],
					ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
					FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],
					FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
					FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
                    [Employment Start Date] = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) ,'MM/dd/yyyy'),
                    [Employment End Date] = convert(varchar(12),enddate.EEDate,101),
					EPSM.EmploymentProjectStatusText AS [Project Status] ,
					[Hiring Status] = hsm.HiringStatusText     
		FROM dbo.Selection AS S WITH (NOLOCK)    
        INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
        INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
        INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
		left JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID     
   inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
        INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
        LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
        LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
           INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
                 INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
                 INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
                 INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
                 LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
                 INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
        LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
                 INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
                 LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
                 LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
                 INNER JOIN CategoryMaster CAM WITH (NOLOCK) ON RM.CategoryID = CAM.CategoryID    
                 LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
                      LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID  
	  LEFT JOIN EmploymentProjectStatusMaster EPSM WITH(NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
      LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID   
        WHERE SS.ActionID = 7 
		--AND OAM.ContractTypeID = 7
		 AND EPSD.EmploymentProjectStatusMasterID = 9   AND SS.CompanyID = 14 
                       AND OAM.HiringStatusID = 2 AND Ms.actionTaken = 7 AND     
         ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate) 
		OR (CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)) 
        AND  S.RequirementID = RM.RequirementID AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   --AND NOT EXISTS (    
    --           SELECT CandidateID    
    --           FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
    --           WHERE a1.CandidateID = S.CandidateID)  
            
         
--------------------------------------------------------------- CONVERTED TO HIRE END ------------------------------------------------------------------------------------------------    
------------------------------------------------------------------- CONCLUDED START --------------------------------------------------------------------------------------    
      SELECT DISTINCT  RM.RequirementID,   
				    RM.RequirementCode AS [SA Code],    
					ISNULL(ClientJobCode, '') AS [Client Code],  
                     ISNULL(JTM.JobTitleID, 0) AS JobTitleID,  
					ISNULL(JTM.JobTitleText, '') AS [Job Title],
					ISNULL(Cam.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 
					 ISNULL(NULLIF(CONCAT(Cm.FirstName, ' ', NULLIF(CONCAT(Cm.LastName, ' '), ' ')), ''), Cm.Email) AS Candidate, 	
					 CM.CandidateCode,
					  [Submission Date] =    
             (    
                 SELECT TOP 1 FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
                 WHERE MS1.SelectionID = SS.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
      ),   
     [Interview Date] =    
             (    
                 SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')    
              FROM dbo.InterviewMaster AS IM WITH (NOLOCK)    
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID     
                  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                    
                 WHERE MS1.SelectionID = SS.SelectionID    
                  AND MS1.ActionTaken = 5                           
             ), 
	   [Hiring Manager]=STUFF(    
                                          (    
                                SELECT  ', '+CHMM.ClientHiringManagerName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
               WHERE RM.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
          ), 1, 1, ''),    
  Department=ISNULL( STUFF(    
    (    
     SELECT  ', '+ DM.DepartmentName    
                                                        
     FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
      INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
    LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
     WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
     FOR XML PATH('')    
    ), 1, 1, ''),'--'),    
	    
   COALESCE(C.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS Location, 
    [Site Tour Date]= '',  
	FORMAT(RM.CreatedDate,'MM/dd/yyyy') as [Job Creation Date],   
	ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
	FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],  
	FORMAT(MS.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date],
	FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
    [Employment Start Date] = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) ,'MM/dd/yyyy'),
    [Employment End Date] = convert(varchar(12),enddate.EEDate,101),
	EmS.EmploymentProjectStatusText AS [Project Status] 
    FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID    
    LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = S.RequirementID    
         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = TM.RequirementID    
         INNER JOIN ClientMaster client WITH (NOLOCK) ON RM.ClientID = client.ClientID    
         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID    
         LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID    
         INNER JOIN RequirementLocation RML WITH (NOLOCK) ON RM.RequirementID = RML.RequirementID    
    LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID    
         INNER JOIN AddressMaster AM WITH (NOLOCK) ON RML.AddressID = AM.AddressID    
         LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
         LEFT OUTER JOIN CityMASter C WITH (NOLOCK) ON ZCM.CityID = C.CityID    
         LEFT OUTER JOIN StateMASter STM WITH (NOLOCK) ON C.StateID = STM.StateID    
         INNER JOIN CategoryMaster CAM WITH (NOLOCK) ON RM.CategoryID = CAM.CategoryID    
         LEFT JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RM.RequirementID = RHMT.RequirementID    
      LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID   
	   LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
    WHERE EPSD.EmploymentProjectStatusMasterID in (2,3,4,5,6,7,8,9) AND  MS.ActionTaken in (7,10) AND SS.CompanyID = 14
  AND CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate  
    AND  S.RequirementID = RM.RequirementID AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	   AND NOT EXISTS (    
               SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = S.CandidateID)  
    
------------------------------------------------------------------------------- CONCLUDED END --------------------------------------------------------------------------------------    
          --------------------------------------------------------------- OFFER ACCEPTED START ------------------------------------------------------------------------------------------------    
     SELECT Distinct VGAH.RequirementID,   
	 			    VGAH.RequirementCode AS [SA Code],    
					ISNULL(VGAH.ClientJobCode, '') AS [Client Code],  
                     ISNULL(VGAH.JobTitleID, 0) AS JobTitleID,  
					ISNULL(VGAH.JobTitleText, '') AS [Job Title],
					ISNULL(CM.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 
					  ISNULL(NULLIF(CONCAT(VGAH.FirstName, ' ', NULLIF(CONCAT(VGAH.LastName, ' '), ' ')), ''), VGAH.Email) AS Candidate

, 
					[Submission Date] =    
					 (    
						 SELECT TOP 1 FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
						 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
							  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
					  INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
							  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
						 WHERE MS1.SelectionID = VGAH.SelectionID    
							   AND MS1.ActionTaken = 3    
							   AND Sm.SubmissionStatus = 2    
					 ),         
					 [Interview Date] =    
						(    
					   SELECT top 1  FORMAT(IM.InterviewDateTime,'MM/dd/yyyy')    
						 FROM dbo.InterviewMaster AS IM WITH (NOLOCK)    
                      INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID     
					  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON IT.MultipleSelectionID = MS1.MultipleSelectionID                    
					  WHERE MS1.SelectionID = VGAH.SelectionID    
                      AND MS1.ActionTaken = 5          
						 ),     
                    [Hiring Manager] = STUFF(    
                                          (    
                                              SELECT ', '+ CHMM.ClientHiringManagerName    
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
                                              WHERE VGAH.RequirementID = RHMT.RequirementID    
                                              FOR XML PATH('')    
                                         ), 1, 1, ''),                                                            
			Department=ISNULL( STUFF(    
                                          (    
                                              SELECT  ', '+ DM.DepartmentName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
												LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
                                              FOR XML PATH('')    
                                        ), 1, 1, ''),'--'),    
						 COALESCE(CTM.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZM.ZIPCode, '') AS Location, 
						 [Site Tour Date]= '',  
					FORMAT(RM.CreatedDate,'MM/dd/yyyy') as [Job Creation Date], 
					ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],
					FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],
					FORMAT(VGAH.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date], 
					FORMAT(OAM.CreatedDate,'MM/dd/yyyy') AS [Offer Date],
                    [Employment Start Date] = FORMAT(ISNULL(e.EmploymentStartDate, OAM.OfferAcceptedStartDate) ,'MM/dd/yyyy'),
                    [Employment End Date] = convert(varchar(12),enddate.EEDate,101),
				    --ISNULL(VGAH.ClientContactName, '--') AS VendorManager,    
        --            ISNULL(VGAH.ContactNumber, '') AS ContactNumber,                      
        --            VGAH.CandidateID,    
        --            SubmittedBy = VGAH.DisplayUserName,    
                 --   VGAH.ActionName AS CurrentAction,    
                    [Hiring Status] = hsm.HiringStatusText 
    from [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)    
          INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = VGAH.RequirementID    
       LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3    
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID    
                   INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
                   INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID    
       LEFT JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager    
       LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = VGAH.AddressID    
                   LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID    
                   LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID    
                   LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID    
       LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID    
       LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID    
       LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID    
       LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID    
       LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON VGAH.RequirementID = RM.RequirementID    
                  INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID    
       LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID   
	   LEFT OUTER JOIN (
							SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
								Group by ED.EmploymentOATXNID 
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
              WHERE VGAH.ActionTaken >= 6     
      AND (VGAH.ActionID NOT IN (8,9,10))    
      AND (VGAH.ActionTaken NOT IN (8,9,10))    
       AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate  --Brijesh, 9174    
      AND VGAH.RequirementID = TM.RequirementID   
	  AND VGAH.SCompanyID = 14 
      AND NOT EXISTS (    
        SELECT CandidateID    
        FROM vw_FlagCandidateList a1 WITH (NOLOCK)   
             WHERE a1.CandidateID = VGAH.CandidateID) AND ( 
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	  
           
----------------------------------------------------------------------------------- OFFER ACCEPTED END --------------------------------------------------------------------------------------    
--------------------------------------------------------------- SHORTLISTED START --------------------------------------------------------------------------------    
        
             SELECT DISTINCT  VGAH.RequirementID,   
				    VGAH.RequirementCode AS [SA Code],    
					ISNULL(VGAH.ClientJobCode, '') AS [Client Code],  
                     ISNULL(VGAH.JobTitleID, 0) AS JobTitleID,  
					ISNULL(VGAH.JobTitleText, '') AS [Job Title],
					ISNULL(CM.CategoryName, '') AS [Job Category],
					ISNULL(RM.PositionsOpened, 0) AS Position, 
					 ISNULL(NULLIF(CONCAT(VGAH.FirstName, ' ', NULLIF(CONCAT(VGAH.LastName, ' '), ' ')), ''), VGAH.Email) AS Candidate
,
					 [Submission Date] =    
				  (    
				   SELECT top 1  FORMAT(SU.SubmissionDate,'MM/dd/yyyy')    
                 FROM dbo.SubmissionTXN AS ST WITH (NOLOCK)    
                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID    
                      INNER JOIN SubmissionByUser SU WITH (NOLOCK) ON SM.SubmissionID = SU.SubmissionID    
					 INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = ST.MultipleSelectionID    
					 WHERE MS1.SelectionID = VGAH.SelectionID    
                       AND MS1.ActionTaken = 3    
                       AND Sm.SubmissionStatus = 2    
					 ),
					 [Interview Date] = '',
					  [Hiring Manager] = STUFF    
							 (    
								(    
								SELECT CONCAT('; ', CHMM.ClientHiringManagerName)    
									FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
										INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
									WHERE VGAH.RequirementID = RHMT.RequirementID    
									FOR XML PATH('')    
								)    
								, 1, 1, ''    
							),         
					 Department=ISNULL( STUFF(    
                                          (    
                                              SELECT  ', '+ DM.DepartmentName    
                                                        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)    
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID    
											LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON CHMM.DepartmentID=DM.DepartmentID    
                                              WHERE RM.RequirementID = RHMT.RequirementID AND DM.DepartmentName IS NOT NULL    
								  FOR XML PATH('')    
                                        ), 1, 1, ''),'--'),    
					COALESCE(CTM.CityName+', ', '')+COALESCE(STM.StateShortName+' ', '')+ISNULL(ZM.ZIPCode, '') AS Location,
					[Site Tour Date]= '',  
					FORMAT(RM.CreatedDate,'MM/dd/yyyy') as [Job Creation Date], 
					ISNULL(FORMAT(RM.RequirementOpenDate, 'MM/dd/yyyy'),'--') AS [Open Date],     
					FORMAT(RM.DueDate,'MM/dd/yyyy') AS [Due Date],    
					-- COUNT(VGAH.MultipleSelectionID) OVER() TotalCount, VGAH.ClientName AS ClientName,    
      --      ISNULL(VGAH.ClientContactName, '--') AS VendorManager,    
                --    ISNULL(VGAH.ContactNumber, '') AS ContactNumber,    
                  --  VGAH.ActionName AS CurrentAction,    
                    FORMAT(VGAH.ActionTakenDate,'MM/dd/yyyy') AS [Action Taken Date] ,
					CASE WHEN SM.ShortlistedStatus = 0 THEN 'Pending'
						WHEN SM.ShortlistedStatus = 1 THEN  'Rejected'
						WHEN SM.ShortlistedStatus = 2 THEN 'Interview Received'
						WHEN SM.ShortlistedStatus = 3 THEN 'Declined'
					END  AS [Shortlisted Status]   
                    --ISNULL(VGAH.DisplayUserName, '--') AS SubmittedFor,    
                    --SubmittedBy = VGAH.DisplayUserName,    
                    --VGAH.CandidateID,     
    --                SubmissionStatus = 'Shortlisted',    
    --                CTM.CityName+', '+STM.StateShortName AS Location,    
    --VGAH.CompanyID as CandidateCompanyID,    
       
             FROM [VW_GeneralisedAdminHeader] AS VGAH WITH (NOLOCK)    
   INNER JOIN #TRequirementIDs TM WITH (NOLOCK) ON TM.RequirementID = VGAH.RequirementID    
   LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3    
   INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = VGAH.MultipleSelectionID    
   LEFT JOIN UserMaster RC WITH (NOLOCK) ON RC.UserID = VGAH.ResourceCoordinator    
   LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = VGAH.AddressID    
            LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID    
      LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID    
            LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID    
   LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON VGAH.RequirementID = RM.RequirementID    
   INNER JOIN CategoryMaster CM WITH (NOLOCK) ON RM.CategoryID = CM.CategoryID      
    LEFT OUTER JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID     
      LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CLM.ClientAccountTypeID = CAT.ClientAccountTypeID    
      WHERE  VGAH.SCompanyID = 14 AND VGAH.ActionTaken >= 4    
    AND CAST(VGAH.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate	 
   AND VGAH.RequirementID = TM.RequirementID AND NOT EXISTS (    
               SELECT CandidateID    
               FROM vw_FlagCandidateList a1 WITH (NOLOCK)   
               WHERE a1.CandidateID = VGAH.CandidateID) AND (    
       ((@ClientID is null or @ClientID = '') and 1=1 and RM.ClientID <> 110)    
        OR    
       ((@ClientID is not null and @ClientID <> '') and RM.ClientID  =@ClientID)    
      )    
      and  (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1)) and (((@ClientAccountID is not null and @ClientAccountID <> 0 ) and  CLM.ClientAccountTypeID = @ClientAccountID)    
       OR((@ClientAccountID is null or @ClientAccountID = 0 ) and 1 = 1))    
	  
    
-------------------------------------------------------------------------- SHORTLISTED END ------------------------------------------------------------------------------------------       
		
			exec [USP_SA_Export_OnboardingDynamic] @StartDate = @StartDate,
												@EndDate   = @EndDate,
												@ClientID  = @ClientID,
												@ClientAccountID = @ClientAccountID,
												@RequirementID = null,
												@CountryID = NULL;
    END   

   DROP TABLE #TRequirementIDs;    
  SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  IF (@@ERROR<>0)    
  BEGIN     
   EXEC uspErrorHandling    
  End     
 END CATCH;    
END

GO

