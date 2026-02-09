CREATE PROCEDURE [Beta_usp_GetAll_Requirement_Assign]

--=============================================
--Author		: Haresh Kyada
--Create date	: 04-11-2015
--Description	: Search Requirements
--Parameters	: Default parameters are Only Open Requirement means  status = 1 and Order by Job Title with Asc Order.

/*
exec [Beta_usp_GetAll_Requirement_Assign]
@PageNo= 1
,@PageSize = 50
,@IsAllRequirement = NULL
,@SearchString = NULL
,@ClientID = NULL
,@VMSManagerID = null
,@StatusID = NULL 
,@StartDate = NULL
,@EndDate = NULL
,@StateID = NULL
,@UserID = 1
,@AccountTypeID =1
,@RoleID =1
,@AccountManagerID = 1
,@TeamLeadID = NULL
,@RecruiterID = NULL
,@OnlyPipelineRequirement = 0
,@PipelineStatusID = null
,@IsRAR = 0
,@IsVetsRequirement = 0
,@OrderBy ='RequirementID'
,@SortBy ='ASC'
,@CandidateID = 0
,@CompanyID =1
	*/
	
@PageNo                  INT           = 1,
@PageSize                INT           = 50,
@IsAllRequirement        BIT           = NULL,
@SearchString            VARCHAR(1500) = NULL,
@ClientID                INT           = NULL,
@VMSManagerID            INT           = NULL,
@StatusID                INT           = NULL,
@StartDate               DATETIME      = NULL,
@EndDate                 DATETIME      = NULL,
@StateID                 INT           = NULL,
@UserID                  INT           = 0,
@AccountTypeID           INT           = NULL,
@RoleID                  INT           = 0,
@AccountManagerID        INT           = NULL,
@TeamLeadID              INT           = NULL,
@RecruiterID             INT           = NULL,
@OnlyPipelineRequirement BIT           = 0,
@PipelineStatusID        BIT           = NULL,
@IsRAR                   BIT           = 0,
@IsVetsRequirement       BIT           = 0,
@OrderBy                 VARCHAR(50)   = 'CreatedDate',
@SortBy                  VARCHAR(5)    = 'DESC',
@CandidateID                  INT           = 0,
@CompanyID               TINYINT       = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT, @SCNT INT= 1; --, @IsVetsRequirementUser bit = 0    
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             CREATE TABLE #BasicSearchRequirement(RequirementID INT);
             CREATE TABLE #BasicSearchRequirementID(RequirementID INT);
             CREATE TABLE #TempRequirementIDs(RequirementID INT);
	

             --set @StatusID=null
             IF @StartDate IS NULL
                OR @StartDate = ''
                 BEGIN
                     SET @StartDate = DATEADD(YEAR, -10, GETDATE());
                 END;
             IF @EndDate IS NULL
                OR @EndDate = ''
                 BEGIN
                     SET @EndDate = GETDATE();
                 END;
             IF @OnlyPipelineRequirement > 0
                 BEGIN
                     PRINT '@OnlyPipelineRequirement';
                     IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement
                         BEGIN
                             INSERT INTO #BasicSearchRequirementID
                                    SELECT DISTINCT
                                           RM.RequirementID
                                    FROM RequirementMaster RM WITH (NOLOCK)
                                         INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                                                              AND RUT.IsRequirementAssignedActive = 1
                                         INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                         INNER JOIN
                                    (
                                        SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                               PipeLinedRequirementID,
                                               IsActive
                                        FROM RequirementPipelineTxn WITH (NOLOCK)
                                    ) X ON X.RN = 1
                                           AND X.PipeLinedRequirementID = RM.RequirementID
                                    WHERE RM.CompanyID = @CompanyID
                                          AND RUT.UserID = @UserID
                                          AND CM.ClientAccountTypeID = @AccountTypeID
                                          AND (((@PipelineStatusID IS NOT NULL
                                                 AND @PipelineStatusID = 1)
                                                AND X.IsActive = 1)
                                               OR ((@PipelineStatusID IS NOT NULL
                                                    AND @PipelineStatusID = 0)
                                                   AND X.IsActive = 0)
                                               OR ((@PipelineStatusID IS NULL)
                                                   AND 1 = 1));
                         END;
                     ELSE
                         BEGIN
                             IF(@RoleID IN(10, 14, 8))  --Search Associate,Team Lead,Recruiter
                                 BEGIN
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT DISTINCT
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                                 INNER JOIN
                                            (
                                                SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                                       PipeLinedRequirementID,
                                                       IsActive
                                                FROM RequirementPipelineTxn WITH (NOLOCK)
                                            ) X ON X.RN = 1
                                                   AND X.PipeLinedRequirementID = RM.RequirementID
                                            WHERE RM.CompanyID = @CompanyID
                                                  AND CM.ClientAccountTypeID = @AccountTypeID
                                                  AND (((@PipelineStatusID IS NOT NULL
                                                         AND @PipelineStatusID = 1)
                                                        AND X.IsActive = 1)
                                                       OR ((@PipelineStatusID IS NOT NULL
                                                            AND @PipelineStatusID = 0)
                                                           AND X.IsActive = 0)
                                                       OR ((@PipelineStatusID IS NULL)
                                                           AND 1 = 1));
                                 END;
                             ELSE
                                 BEGIN
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT DISTINCT
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN
                                            (
                                                SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                                       PipeLinedRequirementID,
                                                       IsActive,
                                                       CreatedDate
                                                FROM RequirementPipelineTxn WITH (NOLOCK)
                                            ) X ON X.RN = 1
                                                   AND X.PipeLinedRequirementID = RM.RequirementID
                                            WHERE RM.CompanyID = @CompanyID
                                                  AND (((@PipelineStatusID IS NOT NULL
                                                         AND @PipelineStatusID = 1)
                                                        AND X.IsActive = 1)
                                                       OR ((@PipelineStatusID IS NOT NULL
                                                            AND @PipelineStatusID = 0)
                                                           AND X.IsActive = 0)
                                                       OR ((@PipelineStatusID IS NULL)
                                                           AND 1 = 1));
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN
                     IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement
                         BEGIN
                             INSERT INTO #BasicSearchRequirementID
                                    SELECT DISTINCT
                                           RM.RequirementID
                                    FROM RequirementMaster RM WITH (NOLOCK)
                                         INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                                                              AND RUT.IsRequirementAssignedActive = 1
                                         INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                    WHERE RM.CompanyID = @CompanyID
                                          AND RUT.UserID = @UserID
                                          AND CM.ClientAccountTypeID = @AccountTypeID
                                          AND NOT EXISTS
                                    (
                                        SELECT 1
                                        FROM RequirementPipelinetxn WITH (NOLOCK)
                                        WHERE PipeLinedRequirementID = RM.RequirementID
                                    );
                         END;
                     ELSE
                         BEGIN
                             IF(@RoleID IN(10, 14, 8))--Search Associate,Team Lead,Recruiter
                                 BEGIN
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT DISTINCT
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                            WHERE RM.CompanyID = @CompanyID
                                                  AND CM.ClientAccountTypeID = @AccountTypeID
                                                  AND NOT EXISTS
                                            (
                                                SELECT 1
                                                FROM RequirementPipelinetxn WITH (NOLOCK)
                                                WHERE PipeLinedRequirementID = RM.RequirementID
                                            );
                                 END;
                             ELSE
                                 BEGIN
                                     PRINT 'role admin';
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT DISTINCT
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                            WHERE RM.CompanyID = @CompanyID
                                                  AND NOT EXISTS
                                            (
                                                SELECT 1
                                                FROM RequirementPipelinetxn WITH (NOLOCK)
                                                WHERE PipeLinedRequirementID = RM.RequirementID
                                            );
                                 END;
                         END;
                 END;
             INSERT INTO #BasicSearchRequirement
                    SELECT *
                    FROM #BasicSearchRequirementID;
             CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON #BasicSearchRequirementID(RequirementID DESC);
		
		
             ------------Basic Search 
             IF(@SearchString IS NOT NULL
                AND @SearchString <> '')
                 BEGIN
                     PRINT 'Search string';
				
                     --Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString) ---replace(replace(@SearchString,char(147),char(34)),char(148),char(34))

                     INSERT INTO #BasicSearchRequirement WITH(TABLOCKX)
                            SELECT RM.RequirementID
                            FROM RequirementSearchString RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(SearchString, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS((RequirementCode,
                                                RequirementJobDescription,
                                                ClientJobCode,
                                                ActualRequirement), @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(ZipCode, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(CityName, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(JobTitleText, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(ClientName, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------------ Filter Requirement Criterias...............
             -------State Wise Search----------------
             IF @StateID <> 0
                 BEGIN
                     PRINT 'stateid';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                            WHERE RM.CompanyID = @CompanyID
                                  AND SM.StateID = @StateID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                            WHERE RM.CompanyID = @CompanyID
                                  AND SM.StateID = @StateID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ Client Wise Search -----------
             IF @ClientID IS NOT NULL
                AND @ClientID <> 0
                 BEGIN
                     PRINT 'clientID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND RM.ClientID = @ClientID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ Requirement Status Wise Search -----------
             IF @StatusID IS NOT NULL
                AND @StatusID <> 0
                 BEGIN
                     PRINT 'statusID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RST.StatusID = @StatusID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;	
             ------ Requirement Date Range Wise Search -----------
             IF @StartDate IS NOT NULL
                AND @StartDate <> 0
                 BEGIN
                     PRINT 'DATE';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONVERT(DATE, isnull(RD.ModifiedDate, isnull(rm.ModifiedDate, rm.CreatedDate))) BETWEEN CONVERT(DATE, @StartDate) AND CONVERT(DATE, @EndDate)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ Account Manager of Requirement Search -----------
             IF @AccountManagerID IS NOT NULL
                AND @AccountManagerID <> 0
                 BEGIN
                     PRINT 'AccountManagerID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.AccountManager = @AccountManagerID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ VMS Manager of Requirement Search -----------
             IF @VMSManagerID IS NOT NULL
                AND @VMSManagerID <> 0
                 BEGIN
                     PRINT 'VMSManagerID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementVMSManager RM WITH (NOLOCK)
                                 INNER JOIN ClientContactTxn RUT WITH (NOLOCK) ON RUT.ClientContactTxnID = RM.ClientContactTxnID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.ClientContactTxnID = @VMSManagerID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ Team Lead of Requirement Search -----------
             IF @TeamLeadID IS NOT NULL
                AND @TeamLeadID <> 0
                 BEGIN
                     PRINT 'TeamLeadID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.TeamLead = @TeamLeadID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             ------ Recruiter of Requirement Search -----------
             IF @RecruiterID IS NOT NULL
                AND @RecruiterID <> 0
                 BEGIN
                     PRINT 'RecruiterID';
                     INSERT INTO #BasicSearchRequirement				
                            --SELECT DISTINCT RM.RequirementID FROM RequirementMaster RM WITH	(NOLOCK)
                            --	INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            --	WHERE RM.CompanyID=@CompanyID 
                            --	AND RUT.TeamLead = @RecruiterID
                            --UNION 
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.UserID = @RecruiterID
                                  AND rut.IsRequirementAssignedActive = 1
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;
             IF @IsVetsRequirement = 1
                 BEGIN
                     PRINT 'IsVetsRequirement';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND RM.IsVetsRequirement = @IsVetsRequirement;
                     SET @SCNT = @SCNT + 1;
                 END;
             IF @IsRAR = 1
                 BEGIN
                     PRINT 'IsRAR';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND RM.IsRAR = @IsRAR;
                     SET @SCNT = @SCNT + 1;
                 END;
             WITH CTE
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,
                             RequirementID
                      FROM #BasicSearchRequirement)
                  INSERT INTO #TempRequirementIDs
                         SELECT CTE.RequirementID
                         FROM CTE
                         WHERE RN = @SCNT;

             ----------- Search Based on All Requirement  
			 --delete assign requirement
			 delete from #TempRequirementIDs where 
			 RequirementID in(
			 select RequirementID FROM Selection WITH(NOLOCK)WHERE CandidateID=@CandidateID
			 union select requirementid from RequirementUserTxn where IsTLApproved=0			 
			  )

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
                    RequirementCloseTentativeDate = isnull(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),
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
                 SELECT COUNT(requirementID)
                 FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                      INNER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                 WHERE RequirementID IS NOT NULL
                       AND RequirementID = rm.RequirementID
                       AND EmailFrom <> 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'
             ),
                    MailOut =
             (
                 SELECT COUNT(requirementID)
                 FROM dbo.Beta_vw_EmailToCandidate etc WITH (NOLOCK)
                      LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                 WHERE RequirementID = rm.RequirementID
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
                 SELECT CONCAT(MandatorySkill1, ', ', MandatorySkill2, ', ', MandatorySkill3, ', ', MandatorySkill4)
                 FROM RequirementSkill
                 WHERE RequirementID = RM.RequirementID
             ),
                    PriorityComment = STUFF(
                                           (
                                               SELECT '+, '+RPS.Comments+'--'+CONVERT( NVARCHAR, RPS.PriorityDateFrom, 101)
                                               FROM RequirementPriorityStartDate RPS WITH (NOLOCK)
                                               WHERE RPS.RequirementID = RM.RequirementID
                                               ORDER BY RPS.PriorityID DESC
                                               FOR XML PATH('')
                                           ), 1, 2, '')
             FROM #TempRequirementIDs bsm
                  INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID
                  LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID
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
             ORDER BY CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 'ASC'
                          THEN JT.JobTitleText
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 'DESC'
                          THEN JT.JobTitleText
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'ClientName'
                               AND @SortBy = 'ASC'
                          THEN CLM.ClientName
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'ClientName'
                               AND @SortBy = 'DESC'
                          THEN CLM.ClientName
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'DueDate'
                               AND @SortBy = 'ASC'
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'DueDate'
                               AND @SortBy = 'DESC'
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'ClientJobCode'
                               AND @SortBy = 'ASC'
                          THEN RM.ClientJobCode
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'ClientJobCode'
                               AND @SortBy = 'DESC'
                          THEN RM.ClientJobCode
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'PriorityDateFrom'
                               AND @SortBy = 'ASC'
                          THEN RPT.Points
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'PriorityDateFrom'
                               AND @SortBy = 'DESC'
                          THEN RPT.Points
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'DESC'
                          THEN RM.CreatedDate
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'ASC'
                          THEN RM.CreatedDate
                      END ASC
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
             OPTION(RECOMPILE);
             DROP TABLE #BasicSearchRequirement;
             DROP TABLE #BasicSearchRequirementID;
             DROP TABLE #TempRequirementIDs;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

