

CREATE PROCEDURE  [Beta_usp_Club_AdminHeader_NewRequirement] 
/*
Author		: Haresh
Created On	: 03/08/2021
Description	: AdminHeader Concluded details...............

EXEC Beta_usp_Club_AdminHeader_NewRequirement 1,50,1,0,'01/01/2021','10/30/2021',0,1081,0,0,NULL,8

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

		-- get requirement ats by client account
		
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
			
			SELECT RAT.RequirementID,RAT.UserID
			INTO #TmpFinal
				FROM RequirementAssignTxn RAT WITH (NOLOCK)
					WHERE RAT.CompanyID = @CompanyID
					AND rat.IsRequirementAssignedActive = 1
					AND RAT.RequirementAssignDate BETWEEN @StartDate AND @EndDate
			


		  SELECT RM.RequirementID,
                    RequirementCode = CASE
                                          WHEN(CLM.ClientName LIKE '%ITCS%'
                                               AND (RM.ClientJobCode IS NOT NULL
                                                    OR RM.ClientJobCode <> ''))
                                          THEN RM.RequirementCode+' - '+RM.ClientJobCode
                                          ELSE RM.RequirementCode
                                      END, -- FOR DOITT - ITCS4 client
                    AM.BaseAddress AS MainAddress,
                    AM.CityName,
                    AM.StateName,
                    AM.ZIPCode,
                    JT.JobTitleText,
                    CLM.ClientName,
                    RD.CreatedDate,
                    RD.ModifiedDate,
					
                    SearchString = STUFF(
                                        (
                                            SELECT ', '+SearchString
                                            FROM RequirementSearchString RSS WITH (NOLOCK) 
                                            -----START Added by Nehal T - 06/12/2017 ----
                                            WHERE RequirementSearchStringID IN
                                            (
                                                SELECT MIN(RequirementSearchStringID)
                                                FROM RequirementSearchString RSSS WITH (NOLOCK)
                                                WHERE RSSS.RequirementID = RM.RequirementID
                                                GROUP BY SearchString
                                            )
                                            FOR XML PATH('')
                                        ), 1, 1, ''),
                    RUC.RequirementUpdateClientText,
                    RR.BillRateFromClient,
                    RR.PayRateToCandidate,
                    PRT.PayRateTypeText,
                    --RequirementCloseTentativeDate = isnull(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),
				RequirementCloseTentativeDate = CONCAT( CONVERT(varchar(10), ISNULL(DueDate,RequirementCloseTentativeDate  ),101)  ,' ', format(ISNULL(DueDate,RequirementCloseTentativeDate  ),'hh:mm tt')),
                    Owners = STUFF(
                                  (
                                      SELECT ', '+UM.DisplayUserName
                                      FROM RequirementAssignTxn RAS WITH (NOLOCK)
                                           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID
                                      WHERE ras.IsRequirementAssignedActive = 1
                                            AND RAS.RequirementID = RM.RequirementID
                                      FOR XML PATH('')
                                  ), 1, 1, ''),
                    TotalRejected = vRJT.TotalRejected,
                    TotalSubmission = ISNULL(TSubmission.TotalSubmission, 0),
                    ReadyToSubmit = ISNULL(RTS.ReadyToSubmit, 0),
                    ActiveSubmission = ISNULL(ASb.ActiveSubmission, 0),
                    RequiredSubmission = ISNULL(CASE
                                                    WHEN PositionsOpened = 0
                                                         OR PositionsOpened IS NULL
                                                    THEN CASE
                                                             WHEN Slots = 0
                                                                  OR Slots IS NULL
                                                             THEN 1 - (ISNULL(ASb.ActiveSubmission, 0))
                                                             ELSE Slots - (ISNULL(ASb.ActiveSubmission, 0))
                                                         END
                                                    ELSE CASE
                                                             WHEN Slots = 0
                                                                  OR Slots IS NULL
                                                             THEN PositionsOpened - (ISNULL(ASb.ActiveSubmission, 0))
                                                             ELSE(PositionsOpened * Slots) - (ISNULL(ASb.ActiveSubmission, 0))
                                                         END
                                                END, 0),
                    MailIn =
             (
                 (SELECT COUNT(requirementID)
                 FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                      INNER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                 WHERE RequirementID IS NOT NULL
                       AND RequirementID = rm.RequirementID
                       AND EmailFolderID  not in (52, 21) )
				   + 
				   (SELECT COUNT(requirementID)
                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                      INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                 WHERE RequirementID IS NOT NULL
                       AND RequirementID = rm.RequirementID
                       AND EmailFolderID  not in (52, 21))
             ),
                    MailOut =
				 (
					(SELECT COUNT(1)
								FROM EmailToCandidate etc WITH (nolock)
									LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID
									LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID =  RM.RequirementID
									 AND etc.CompanyID = @CompanyID)
					   +
					   (SELECT COUNT(1)
								FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
									LEFT JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID
									LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID =  RM.RequirementID
									 AND etc.CompanyID = @CompanyID)

				 ),
                    ReqPriorSort.IsPriority,
                    Approved = CONVERT(        BIT, (CASE
                                                         WHEN RUT.IsTLApproved = 1
                                                         THEN 1
                                                         ELSE 0
                                                     END)),
                    ST.StatusName,
                    RM.DueDate,
                    IsPipelineReq = CASE
                                        WHEN EXISTS
             (
                 SELECT 1
                 FROM RequirementPipelineTxn WITH (NOLOCK)
                 WHERE PipeLinedRequirementID = rm.RequirementID
             )
                                        THEN 1
                                        ELSE 0
                                    END,
                    CallConfirmedOnPriority =
             (
                 SELECT COUNT(0)
                 FROM Selection S WITH (NOLOCK)
                      LEFT JOIN
                 (
                     SELECT CandidateID,
                            RequirementID,
                            COUNT(0) AS cnt
                     FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                     GROUP BY CandidateID,
                              RequirementID
                 ) CCall ON CCall.CandidateID = s.CandidateID
                            AND CCall.RequirementID = s.RequirementID
                 WHERE s.PriorityID = 1
                       AND s.RequirementID = rm.RequirementID
                       AND CCall.cnt IS NULL
             ),
                    rm.IsVetsRequirement,
                    TeamLeadName = TLUM.DisplayUserName,
                    AccountManagerName = AMUM.DisplayUserName,
                    CallConfirmedOnPriorityCount = SUM(CASE
                                                           WHEN
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM Selection S WITH (NOLOCK)
                                                               LEFT JOIN
                                                          (
                                                              SELECT CandidateID,
                                                                     RequirementID,
                                                                     COUNT(0) AS cnt
                                                              FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                                                              GROUP BY CandidateID,
                                                                       RequirementID
                                                          ) CCall ON CCall.CandidateID = s.CandidateID
                                                                     AND CCall.RequirementID = s.RequirementID
                                                          WHERE s.PriorityID = 1
                                                                AND s.RequirementID = rm.RequirementID
                                                                AND CCall.cnt IS NULL
                                                      ) >= 1
                                                           THEN 1
                                                           ELSE 0
                                                       END) OVER(),
                    Requirement24hrswith0Submissions = SUM(CASE
                                                               WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) >= 24
                                                                    AND ISNULL(TSubmission.TotalSubmission, 0) = 0
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER(),
                    Requirement24hrswithHighPriority = SUM(CASE
                                                               WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) <= 24
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER(),
                    ApprovedCount = SUM(CASE
                                            WHEN RUT.IsTLApproved = 1
                                                 AND Rut.IsRCApproved = 1
                                            THEN 0
                                            ELSE 1
                                        END) OVER(),
                    IsPriorityCount = SUM(CASE
                                              WHEN ReqPriorSort.IsPriority = 1
                                              THEN 1
                                              ELSE 0
                                          END) OVER(),
                    RPT.Points,
                    ModifiedBy = UM.DisplayUserName,
                    TotalSMS =
             (
                 SELECT COUNT(0)
                 FROM SMSMaster SMS WITH (NOLOCK)
                 WHERE SMS.RequirementID = RM.RequirementID
             ),
                    TotalCall =
             (
                 SELECT COUNT(0)
                 FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                 WHERE cct.RequirementID = RM.RequirementID
             ),
             TotalCount = COUNT(RM.RequirementID) OVER(),
             RequirementSkills =
				(
                 SELECT top 1 CONCAT(MandatorySkill1, ', ', MandatorySkill2, ', ', MandatorySkill3, ', ', MandatorySkill4)
                 FROM RequirementSkill
                 WHERE RequirementID = RM.RequirementID
				),
               PriorityComment = STUFF(
                                           (
                                               SELECT '+, '+RPS.Comments+'--'+CONVERT( NVARCHAR, RPS.PriorityDateFrom, 101)+'--'+ ISNULL(UMM.DisplayUserName,'')
                                               FROM RequirementPriorityStartDate RPS WITH (NOLOCK) 
											   LEFT JOIN UserMaster UMM WITH(NOLOCK) ON RPS.CreatedBy = UMM.UserID
                                               WHERE RPS.RequirementID = RM.RequirementID
                                               ORDER BY RPS.PriorityID DESC
                                               FOR XML PATH('')
                                           ), 1, 2, '')
								   ,J.JobTypeID
								   ,RI.AAI
								   ,RI.TAI
								   ,RM.RequirementDuration
								   ,rm.RequirementOpenDate
								   ,club.ClubName
								   ,PCM.PriorityCategoryName
								   ,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate	THEN 'New Reqs'	ELSE 'Old Reqs' END as ReqPriority
								   ,CreatedTime=Convert(varchar,RM.CreatedDate,108) 
								   ,ModifiedTime=Convert(varchar,RM.ModifiedDate,108)
								   ,CCM.CategoryName
             FROM #TmpFinal bsm
                  INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  
				  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID
                  LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID
                  LEFT JOIN UserMaster SDM WITH(NOLOCK) ON SDM.UserID=RUT.SDMID
				  LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON TeamLead.UserID=RUT.TeamLead
				  LEFT OUTER JOIN UserMaster TR WITH (NOLOCK) ON TR.UserID = bsm.UserID

				  LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID
                  LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID
                  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                  LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN PayRateTypeMaster PRT WITH (NOLOCK) ON PRT.PayRateTypeID = RR.PayRateTypeID
                  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID
                  LEFT OUTER JOIN Beta_vw_TotalSubmission TSubmission WITH (NOLOCK) ON TSubmission.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_ReadyToSubmit RTS WITH (NOLOCK) ON RTS.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_ActiveSubmission ASb WITH (NOLOCK) ON ASb.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_TotalRejected vRJT WITH (NOLOCK) ON vRJT.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementPointsTxn RPT WITH (NOLOCK) ON RPT.RequirementID = RM.RequirementID
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RM.ModifiedBy
				  LEFT JOIN RequirementIndicator RI WITH(NOLOCK) ON RI.RequirementID = RM.RequirementID
				  LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
				  LEFT OUTER JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID
				  LEFT OUTER JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CLM.PriorityCategoryID
				  
                  LEFT OUTER JOIN
					(
					    SELECT RequirementID,
							 MAX(PriorityDateFrom) AS PriorityDateFrom,
							 IsPriority
					    FROM RequirementPriorityStartDate WITH (NOLOCK)
					    WHERE IsPriority = 1
					    GROUP BY RequirementID,
							   IsPriority
					) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID
					LEFT OUTER JOIN JobTypeMaster J WITH(NOLOCK) ON RM.JobTypeID=J.JobTypeID
			WHERE RM.CompanyID=@CompanyID				
				AND (((@RoleID = 2) AND RUT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND RUT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND RUT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
					OR ((@RoleID=8)	AND  TR.UserID IN(SELECT UserID FROM @UserTemp) )
					OR (@RoleID=0 AND 1=1)
				)
			AND CCM.ClubID=ISNULL(@ClubID,CCM.ClubID)
			AND ((@IsClient=0 AND 1 = 1) 
				OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
				)--Nehal
			ORDER BY RM.RequirementID DESC
			Offset @firstRecord rows
			Fetch Next @pageSize rows only option(Recompile);
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

