/*           
Author       : Final Patel          
Created ON   : 12-01-2026          
Description  : Retrieves candidate details based on CallPurpose For JobSeeker Candidate Group      
Parameters   : @CallPurpose (INT) - Specifies the unique of CallPurpose        
      @CompanyID (INT)        
               @PageNo (INT) - The page number to retrieve (1-based index)         
               @PageSize (INT) - The number of records per page         
               @TotalCount (INT OUTPUT) - Returns the total number of rows for the query         
               @FilterType (INT) - Filter for DNC and UnSubscribedSMS:         
                   0 = No filter (default), 1 = IsDNC=0, 2 = UnSubscribedSMS=0, 3 = Both IsDNC=0 and UnSubscribedSMS=0   
*/  
CREATE PROCEDURE dbo.Beta_usp_CC_JobSeeker  
(  
    @CallPurpose INT,  
    @CompanyID INT,  
    @PageNo INT,  
    @PageSize INT,  
    @TotalCount INT OUTPUT,  
    @FilterType INT,  
    @FromDate DATE,  
    @ToDate DATE  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
 BEGIN TRY  
   
 IF @PageNo < 1 SET @PageNo = 1;  
 IF @PageSize < 1 SET @PageSize = 10;  
  
    DECLARE @Offset INT = (@PageNo - 1) * @PageSize;  
  
    /* -------- Date Normalization -------- */  
    IF @FromDate IS NOT NULL AND @ToDate IS NULL  
        SET @ToDate = CAST(GETDATE() AS DATE);  
  
    IF @FromDate IS NOT NULL AND @ToDate IS NOT NULL  
    BEGIN  
        IF DATEDIFF(DAY, @FromDate, @ToDate) > 365  
            SET @FromDate = DATEADD(DAY, -365, @ToDate);  
    END  
  
    DECLARE @EffectiveFromDate DATETIME =  
        ISNULL(CAST(@FromDate AS DATETIME), DATEADD(YEAR, -1, GETDATE()));  
  
    DECLARE @EffectiveToDate DATETIME =  
        ISNULL(DATEADD(DAY, 1, CAST(@ToDate AS DATETIME)), GETDATE());  
    
  --  
    IF @CallPurpose = '1'  
 BEGIN    
   -- Calculate total count    
   SELECT @TotalCount = COUNT(*)    
   FROM dbo.CandidateMaster CM WITH(NOLOCK)    
    LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID    
   WHERE CM.ProfileUpdatedOn = CM.CreatedDate    
    AND CM.CreatedDate IS NOT NULL    
    AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate   
    AND CM.ModifiedDate <  @EffectiveToDate    
    AND (    
     @FilterType = 0 OR    
     (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR    
     (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR    
     (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0) AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
    )    
    AND NOT EXISTS (    
     SELECT 1    
     FROM dbo.CandidateCallConversationTxn CCT    
     WHERE CCT.CandidateId = CM.CandidateID    
       AND CCT.CandidateCallConversationDate >= DATEADD(DAY, -7, GETDATE())    
    );    
    
   -- Paginated result    
   SELECT DISTINCT    
    CM.CandidateID,    
    CM.FirstName + ' ' + CM.LastName AS FullName,    
    CM.Email,    
    CM.Mobile AS PhoneNumber,    
    CM.ProfileUpdatedOn AS LastUpdatedDate,    
    Flags.UnSubscribedSMS AS UnSubscribedSMS,    
    Flags.DNC AS IsDNC    
   FROM    
    dbo.CandidateMaster CM WITH(NOLOCK)    
    LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID    
   WHERE    
    CM.ProfileUpdatedOn = CM.CreatedDate    
    AND CM.CreatedDate IS NOT NULL    
    AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
    AND (    
     @FilterType = 0 OR    
     (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR    
     (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR    
     (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0) AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))    
    )    
    AND NOT EXISTS (    
     SELECT 1    
     FROM dbo.CandidateCallConversationTxn CCT    
     WHERE CCT.CandidateId = CM.CandidateID    
       AND CCT.CandidateCallConversationDate >= DATEADD(DAY, -7, GETDATE())    
    )    
   ORDER BY    
    CM.ProfileUpdatedOn DESC    
   OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;    
    END    
    -- 2. Not Logged In for 10 Days          
   ELSE IF @CallPurpose = '2'          
   BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(DISTINCT CM.CandidateID)     
            FROM dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN (      
     SELECT CandidateID, MAX(LoginTimeStamp) AS LastLoginTimeStamp     
                FROM dbo.CandidateLoginTxn WITH(NOLOCK)     
                GROUP BY CandidateID      
    ) CLT ON CM.CandidateID = CLT.CandidateID     
                LEFT JOIN dbo.CandidateFlag CF WITH(NOLOCK) ON CM.CandidateID = CF.CandidateID     
                LEFT JOIN dbo.FlagMaster FM WITH(NOLOCK) ON CF.FlagID = FM.FlagID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE (CLT.LastLoginTimeStamp IS NULL OR CLT.LastLoginTimeStamp <= DATEADD(DAY, -10, GETDATE()))     
                AND (FM.FlagName NOT IN ('DNC', 'Unsubscribe', 'Inactive', 'Unresponsive By Email', 'Unresponsive By Phone') OR FM.FlagName IS NULL)     
                AND CM.ProfileUpdatedOn IS NOT NULL     
                AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate        
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result         
            SELECT DISTINCT     
                CM.CandidateID,     
                CM.FirstName + ' ' + CM.LastName AS FullName,     
                CM.Email,     
                CM.Mobile AS PhoneNumber,     
                CM.ProfileUpdatedOn AS LastUpdatedDate,     
                CLT.LastLoginTimeStamp AS LastLoginDate,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN (      
     SELECT CandidateID, MAX(LoginTimeStamp) AS LastLoginTimeStamp     
                FROM dbo.CandidateLoginTxn WITH(NOLOCK)     
                GROUP BY CandidateID      
    ) CLT ON CM.CandidateID = CLT.CandidateID     
                LEFT JOIN     
                dbo.CandidateFlag CF WITH(NOLOCK) ON CM.CandidateID = CF.CandidateID     
                LEFT JOIN     
                dbo.FlagMaster FM WITH(NOLOCK) ON CF.FlagID = FM.FlagID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE          
     (CLT.LastLoginTimeStamp IS NULL OR CLT.LastLoginTimeStamp <= DATEADD(DAY, -10, GETDATE()))     
                AND (FM.FlagName NOT IN ('DNC', 'Unsubscribe', 'Inactive', 'Unresponsive By Email', 'Unresponsive By Phone') OR FM.FlagName IS NULL)     
                AND CM.ProfileUpdatedOn IS NOT NULL     
                AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
    (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
     CM.ProfileUpdatedOn DESC         
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END       
      
            -- 3. Resume Not Uploaded          
            ELSE IF @CallPurpose = '3'          
            BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN dbo.CandidateResume CR WITH(NOLOCK) ON CM.CandidateID = CR.CandidateID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE CR.CandidateID IS NULL     
                AND CM.ProfileUpdatedOn IS NOT NULL     
                AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate        
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result         
            SELECT DISTINCT     
                CM.CandidateID,     
                CM.FirstName + ' ' + CM.LastName AS FullName,     
                CM.Email,     
                CM.Mobile AS PhoneNumber,     
                CM.ProfileUpdatedOn AS LastUpdatedDate,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN     
                dbo.CandidateResume CR WITH(NOLOCK) ON CM.CandidateID = CR.CandidateID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE          
                    CR.CandidateID IS NULL     
                AND CM.ProfileUpdatedOn IS NOT NULL     
                AND CM.CompanyID = @CompanyID    
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
                    CM.ProfileUpdatedOn DESC         
              OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END          
            -- 4. Assessment Not Completed          
            ELSE IF @CallPurpose = '4'          
            BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN dbo.Selection S WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE S.SelectionID IS NULL     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
    (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result         
            SELECT DISTINCT     
                CM.CandidateID,     
                CM.FirstName + ' ' + CM.LastName AS FullName,     
                CM.Email,     
                CM.Mobile AS PhoneNumber,     
                CM.ProfileUpdatedOn AS LastUpdatedDate,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN     
                dbo.Selection S WITH(NOLOCK) ON CM.CandidateID = S.CandidateID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE          
                    S.SelectionID IS NULL     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
                    CM.ProfileUpdatedOn DESC         
                OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END          
            -- 5. Survey Not Completed          
            ELSE IF @CallPurpose = '5'          
            BEGIN     
            DECLARE @CandidateID TABLE (ID INT IDENTITY PRIMARY KEY,     
                CandidateID INT);     
     
            INSERT INTO @CandidateID     
                (CandidateID)     
            SELECT CandidateID     
            FROM dbo.CandidateMaster WITH(NOLOCK)     
            WHERE Email IN (          
                    SELECT DISTINCT EmailTo     
            FROM dbo.EmailToCandidate WITH(NOLOCK)     
            WHERE EmailSubject LIKE '%Survey%' AND EmailTo <> ''          
                );     
     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE CM.CandidateID IN (          
                    SELECT CandidateID     
                FROM @CandidateID     
                WHERE CandidateID NOT IN (          
                        SELECT CandidateID     
                FROM dbo.CandidateSurveyTxn WITH(NOLOCK)     
                WHERE CandidateID IN (SELECT CandidateID     
                    FROM @CandidateID)     
                    AND SurveyResponseID IN (          
                            SELECT SurveyResponseID     
                    FROM dbo.SurveyResponse WITH(NOLOCK)     
                    WHERE MemberID IN (SELECT CandidateID     
                        FROM @CandidateID)     
                        AND SurveyMemberTypeID = 2          
                        )          
                    )          
                )     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result         
            SELECT DISTINCT     
                CM.CandidateID,     
                CM.FirstName + ' ' + CM.LastName AS FullName,     
                CM.Email,     
                CM.Mobile AS PhoneNumber,     
                CM.ProfileUpdatedOn AS LastUpdatedDate,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON CM.CandidateID = Flags.CandidateID     
            WHERE          
                    CM.CandidateID IN (          
                        SELECT CandidateID     
                FROM @CandidateID     
                WHERE CandidateID NOT IN (          
                            SELECT CandidateID     
                FROM dbo.CandidateSurveyTxn WITH(NOLOCK)     
                WHERE CandidateID IN (SELECT CandidateID     
                    FROM @CandidateID)     
                    AND SurveyResponseID IN (          
                                SELECT SurveyResponseID     
                    FROM dbo.SurveyResponse WITH(NOLOCK)     
                    WHERE MemberID IN (SELECT CandidateID     
                        FROM @CandidateID)     
                        AND SurveyMemberTypeID = 2          
                            )          
                        )          
                    )     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
                    CM.ProfileUpdatedOn DESC         
                OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END  
    -- 7. Missing Email or Address          
            ELSE IF @CallPurpose = '7'          
   BEGIN     
            -- Calculate total count         
            SELECT @TotalCount = COUNT(*)     
            FROM dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN dbo.CandidateContactTxn CCT WITH(NOLOCK)     
                ON CM.CandidateID = CCT.CandidateID     
                LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)     
                ON CM.CandidateID = Flags.CandidateID     
            WHERE      
     (     
      (CM.Email IS NULL OR CM.Email = '') -- Missing primary email     
                AND NOT EXISTS (               -- No record in CandidateAdditionalEmail     
       SELECT 1     
                FROM dbo.CandidateAdditionalEmail CAE WITH(NOLOCK)     
                WHERE CAE.CandidateID = CM.CandidateID     
      )     
     )     
                OR CCT.AddressID IS NULL -- Missing address     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
                (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)));     
     
            -- Paginated result         
            SELECT DISTINCT     
                CM.CandidateID,     
                CM.FirstName + ' ' + CM.LastName AS FullName,     
                CM.Email,     
                CM.Mobile AS PhoneNumber,     
                CM.ProfileUpdatedOn AS LastUpdatedDate,     
                Flags.UnSubscribedSMS AS UnSubscribedSMS,     
                Flags.DNC AS IsDNC     
            FROM     
                dbo.CandidateMaster CM WITH(NOLOCK)     
                LEFT JOIN     
                dbo.CandidateContactTxn CCT WITH(NOLOCK)     
                ON CM.CandidateID = CCT.CandidateID     
                LEFT JOIN     
                dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK)     
                ON CM.CandidateID = Flags.CandidateID     
            WHERE          
     (     
      (CM.Email IS NULL OR CM.Email = '')     
                AND NOT EXISTS (     
       SELECT 1     
                FROM dbo.CandidateAdditionalEmail CAE WITH(NOLOCK)     
                WHERE CAE.CandidateID = CM.CandidateID     
      )     
     )     
                OR CCT.AddressID IS NULL     
                AND CM.CompanyID = @CompanyID     
    AND CM.ModifiedDate >= @EffectiveFromDate    
    AND CM.ModifiedDate <  @EffectiveToDate    
                AND     
                (@FilterType = 0 OR     
                (@FilterType = 1 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0)) OR     
    (@FilterType = 2 AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR     
                (@FilterType = 3 AND     
                (Flags.DNC IS NULL OR Flags.DNC = 0) AND     
                (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)))     
            ORDER BY          
     CM.ProfileUpdatedOn DESC         
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;     
        END   
  -- =============================================================================  
  -- 8  Initial Call   
  ELSE IF @CallPurpose = '8'  
  BEGIN  
   /* -------- Total Count -------- */  
   SELECT @TotalCount = COUNT(DISTINCT SS2.SelectionID)  
   FROM EventsCalendar EC2 WITH (NOLOCK)  
   INNER JOIN EventsFollowUp EF2 WITH (NOLOCK)  
    ON EF2.EventsCalendarID = EC2.EventsCalendarID  
   INNER JOIN Selection SS2 WITH (NOLOCK)  
    ON SS2.SelectionID = EF2.SelectionID  
   INNER JOIN FollowUpTypeMaster FTM2 WITH (NOLOCK)  
    ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID  
   INNER JOIN MultipleSelection MS2 WITH (NOLOCK)  
    ON MS2.SelectionID = SS2.SelectionID  
   INNER JOIN RequirementMaster RM WITH (NOLOCK)  
    ON RM.RequirementID = SS2.RequirementID  
   INNER JOIN ClientMaster CLM WITH (NOLOCK)  
    ON RM.ClientId = CLM.ClientId  
   INNER JOIN CandidateMaster CM WITH (NOLOCK)  
    ON CM.CandidateID = SS2.CandidateID  
   WHERE MS2.ActionTaken = 1  
     AND CM.ModifiedDate >= @EffectiveFromDate  
     AND CM.ModifiedDate < @EffectiveToDate  
     AND CM.LinkID IS NULL  
     AND CM.CompanyID = @CompanyID;  
  
   /* -------- Paginated Result -------- */  
   SELECT DISTINCT  
    CLM.ClientName,  
    RM.RequirementCode,  
    CM.Email,  
    CM.Mobile AS PhoneNumber,  
    CM.FirstName + ' ' + CM.LastName AS FullName,    
    CM.ProfileUpdatedOn AS LastUpdatedDate,  
    MS2.ActionTakenDate AS AssessmentDate,  
    Recruiter = STUFF((  
     SELECT ', ' + UM.DisplayUserName  
     FROM RequirementAssignTxn RAT WITH (NOLOCK)  
     INNER JOIN UserMaster UM WITH (NOLOCK)  
      ON UM.UserID = RAT.UserID  
     WHERE RAT.RequirementID = SS2.RequirementID  
     FOR XML PATH(''), TYPE  
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''),  
    SDM = STUFF((  
     SELECT ', ' + UM.DisplayUserName  
     FROM RequirementUserTxn RUT WITH (NOLOCK)  
     INNER JOIN UserMaster UM WITH (NOLOCK)  
      ON UM.UserID = RUT.SDMID  
     WHERE RUT.RequirementID = SS2.RequirementID  
     FOR XML PATH(''), TYPE  
    ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''),  
    ISNULL(CCD.DisplayUserName, '--') AS CallDoneBy,  
    CASE  
     WHEN CCD.CandidateCallConversationDate IS NULL  
       OR CCD.CandidateCallConversationDate = '1900-01-01'  
     THEN ''  
     ELSE CONVERT(VARCHAR(10), CCD.CandidateCallConversationDate, 120)  
    END AS CandidateCallConversationDate,  
    CCD.CallSummary,  
    CASE WHEN CCD.DisplayUserName IS NULL THEN 0 ELSE 1 END AS [Call Done],  
    CASE WHEN MS2.UserID = 1560 THEN 'Artie' ELSE 'Recruiter' END AS [Source]  
   FROM EventsCalendar EC2 WITH (NOLOCK)  
   INNER JOIN EventsFollowUp EF2 WITH (NOLOCK)  
    ON EF2.EventsCalendarID = EC2.EventsCalendarID  
   INNER JOIN Selection SS2 WITH (NOLOCK)  
    ON SS2.SelectionID = EF2.SelectionID  
   INNER JOIN FollowUpTypeMaster FTM2 WITH (NOLOCK)  
    ON FTM2.FollowUpTypeID = EF2.FollowUpTypeID  
   INNER JOIN MultipleSelection MS2 WITH (NOLOCK)  
    ON MS2.SelectionID = SS2.SelectionID  
   INNER JOIN RequirementMaster RM WITH (NOLOCK)  
    ON RM.RequirementID = SS2.RequirementID  
   INNER JOIN ClientMaster CLM WITH (NOLOCK)  
    ON RM.ClientId = CLM.ClientId  
   INNER JOIN CandidateMaster CM WITH (NOLOCK)  
    ON CM.CandidateID = SS2.CandidateID  
   LEFT JOIN (  
    SELECT DISTINCT  
     UM.DisplayUserName,  
     CCC.CandidateCallConversationDate,  
     CCC.CandidateID,  
     CCC.RequirementID,  
     CC.CallSummary  
    FROM CandidateCallConversationTxn CCC WITH (NOLOCK)  
    INNER JOIN UserMaster UM WITH (NOLOCK)  
     ON UM.UserID = CCC.UserID  
    INNER JOIN CallConversation CC WITH (NOLOCK)  
     ON CC.CallConversationID = CCC.CallConversationID  
   ) CCD  
    ON CCD.CandidateID = SS2.CandidateID  
      AND CCD.RequirementID = SS2.RequirementID  
   WHERE MS2.ActionTaken = 1  
     AND CM.ModifiedDate >= @EffectiveFromDate  
     AND CM.ModifiedDate < @EffectiveToDate  
     AND CM.LinkID IS NULL  
     AND CM.CompanyID = @CompanyID  
   ORDER BY CM.ProfileUpdatedOn DESC   
   OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;  
  END  
  
  -- =============================================================================  
  -- 9  Monthly CheckIn   
  ELSE IF @CallPurpose = '9'  
  BEGIN  
   /* -------- Total Count -------- */  
   SELECT @TotalCount = COUNT(DISTINCT c.CandidateID)  
   FROM Beta_vw_Candidate_All_Detail c WITH (NOLOCK)  
   INNER JOIN dbo.CandidateMaster CM WITH (NOLOCK)   
   ON CM.CandidateID = c.CandidateID  
   LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON c.CandidateID = Flags.CandidateID  
   WHERE CM.ModifiedDate >= @EffectiveFromDate  
   AND CM.ModifiedDate < @EffectiveToDate  
   AND CM.CompanyID = @CompanyID  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailReceiveFromSvcMaster e1 WITH (NOLOCK)  
      INNER JOIN EmailReceiveFromSvcCandidate e2 WITH (NOLOCK)  
       ON e2.EmailReceiveFromSvcID = e1.EmailReceiveFromSvcID  
      WHERE e2.CandidateID = c.CandidateID  
     AND e1.EmailReceiveDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailToCandidate e3 WITH (NOLOCK)  
      INNER JOIN EmailToCandidateTxn e4 WITH (NOLOCK)  
       ON e4.EmailToCandidateID = e3.EmailToCandidateID  
      WHERE e4.CandidateID = c.CandidateID  
     AND e3.EmailSentDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM CandidateCallConversationTxn cct WITH (NOLOCK)  
      WHERE cct.CandidateID = c.CandidateID  
     AND cct.CandidateCallConversationDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SMSMaster s WITH (NOLOCK)  
      WHERE s.CandidateID = c.CandidateID  
     AND s.SMSDateTime >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND (  
      @FilterType = 0 OR  
      (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR  
      (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR  
      (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)   
           AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))  
     );  
  
   /* -------- Paginated Result -------- */  
   SELECT DISTINCT  
    c.CandidateID,  
    c.CandidateName AS FullName,  
    c.Email,  
    CM.ProfileUpdatedOn AS LastUpdatedDate,  
    c.Mobile AS PhoneNumber,  
    c.ZIPCode,  
    Flags.UnSubscribedSMS AS UnSubscribedSMS,  
    Flags.DNC AS IsDNC  
   FROM Beta_vw_Candidate_All_Detail c WITH (NOLOCK)  
   INNER JOIN dbo.CandidateMaster CM WITH (NOLOCK)   
   ON CM.CandidateID = c.CandidateID  
   LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON c.CandidateID = Flags.CandidateID  
   WHERE CM.ModifiedDate >= @EffectiveFromDate  
   AND CM.ModifiedDate < @EffectiveToDate  
   AND CM.CompanyID = @CompanyID  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailReceiveFromSvcMaster e1 WITH (NOLOCK)  
      INNER JOIN EmailReceiveFromSvcCandidate e2 WITH (NOLOCK)  
       ON e2.EmailReceiveFromSvcID = e1.EmailReceiveFromSvcID  
      WHERE e2.CandidateID = c.CandidateID  
     AND e1.EmailReceiveDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailToCandidate e3 WITH (NOLOCK)  
      INNER JOIN EmailToCandidateTxn e4 WITH (NOLOCK)  
       ON e4.EmailToCandidateID = e3.EmailToCandidateID  
      WHERE e4.CandidateID = c.CandidateID  
     AND e3.EmailSentDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM CandidateCallConversationTxn cct WITH (NOLOCK)  
      WHERE cct.CandidateID = c.CandidateID  
     AND cct.CandidateCallConversationDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SMSMaster s WITH (NOLOCK)  
      WHERE s.CandidateID = c.CandidateID  
     AND s.SMSDateTime >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND (  
      @FilterType = 0 OR  
      (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR  
      (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR  
      (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)   
           AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))  
     )  
   ORDER BY CM.ProfileUpdatedOn DESC   
   OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;  
  END  
  
  -- =============================================================================  
  -- 10 = At Risk Member Call   
  ELSE IF @CallPurpose = '10'  
  BEGIN  
   /* -------- Total Count -------- */  
   SELECT @TotalCount = COUNT(DISTINCT c.CandidateID)  
   FROM Beta_vw_Candidate_All_Detail c WITH (NOLOCK)  
   INNER JOIN dbo.CandidateMaster CM WITH (NOLOCK)   
   ON CM.CandidateID = c.CandidateID  
   LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON c.CandidateID = Flags.CandidateID  
   WHERE CM.ModifiedDate >= @EffectiveFromDate  
   AND CM.ModifiedDate < @EffectiveToDate  
   AND CM.CompanyID = @CompanyID  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SubmissionResume sr WITH (NOLOCK)  
      WHERE sr.CandidateID = c.CandidateID  
     AND sr.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)  
      INNER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK)  
       ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID  
      WHERE erc.CandidateID = c.CandidateID  
     AND erm.EmailReceiveDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailToCandidate etc WITH (NOLOCK)  
      INNER JOIN EmailToCandidateTxn etx WITH (NOLOCK)  
       ON etx.EmailToCandidateID = etc.EmailToCandidateID  
      WHERE etx.CandidateID = c.CandidateID  
     AND etc.EmailSentDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM CandidateCallConversationTxn cct WITH (NOLOCK)  
      WHERE cct.CandidateID = c.CandidateID  
     AND cct.CandidateCallConversationDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SMSMaster sm WITH (NOLOCK)  
      WHERE sm.CandidateID = c.CandidateID  
     AND sm.SMSDateTime >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM AuditLog al WITH (NOLOCK)  
      WHERE al.MemberTypePrimaryKey = c.CandidateID  
     AND al.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     AND (  
      al.LogLabel IN ('Direct Employee Job - Click Event', 'Direct Employee Job Click')  
      OR (al.LogTypeTableName = 'RequirementMaster' AND al.LogLabel = 'Job Viewed')  
     )  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM AuditLog al1 WITH (NOLOCK)  
      WHERE al1.MemberTypePrimaryKey = c.CandidateID  
     AND al1.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     AND al1.LogTypeTableName = 'RequirementMaster'  
     AND al1.LogLabel = 'Applied Job'  
     )  
     AND (  
      @FilterType = 0 OR  
      (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR  
      (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR  
      (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)   
           AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))  
     );  
  
   /* -------- Paginated Result -------- */  
   SELECT DISTINCT  
    c.CandidateID,  
    c.CandidateName AS FullName,  
    c.Email,  
    CM.ProfileUpdatedOn AS LastUpdatedDate,  
    c.Mobile AS PhoneNumber,  
    c.ZIPCode,  
    Flags.UnSubscribedSMS AS UnSubscribedSMS,  
    Flags.DNC AS IsDNC  
   FROM Beta_vw_Candidate_All_Detail c WITH (NOLOCK)  
   INNER JOIN dbo.CandidateMaster CM WITH (NOLOCK)   
   ON CM.CandidateID = c.CandidateID  
   LEFT JOIN dbo.Beta_vw_Candidate_Flags Flags WITH(NOLOCK) ON c.CandidateID = Flags.CandidateID  
   WHERE CM.ModifiedDate >= @EffectiveFromDate  
   AND CM.ModifiedDate < @EffectiveToDate  
   AND CM.CompanyID = @CompanyID  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SubmissionResume sr WITH (NOLOCK)  
      WHERE sr.CandidateID = c.CandidateID  
     AND sr.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)  
      INNER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK)  
       ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID  
      WHERE erc.CandidateID = c.CandidateID  
     AND erm.EmailReceiveDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM EmailToCandidate etc WITH (NOLOCK)  
      INNER JOIN EmailToCandidateTxn etx WITH (NOLOCK)  
       ON etx.EmailToCandidateID = etc.EmailToCandidateID  
      WHERE etx.CandidateID = c.CandidateID  
     AND etc.EmailSentDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM CandidateCallConversationTxn cct WITH (NOLOCK)  
      WHERE cct.CandidateID = c.CandidateID  
     AND cct.CandidateCallConversationDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM SMSMaster sm WITH (NOLOCK)  
      WHERE sm.CandidateID = c.CandidateID  
     AND sm.SMSDateTime >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM AuditLog al WITH (NOLOCK)  
      WHERE al.MemberTypePrimaryKey = c.CandidateID  
     AND al.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     AND (  
      al.LogLabel IN ('Direct Employee Job - Click Event', 'Direct Employee Job Click')  
      OR (al.LogTypeTableName = 'RequirementMaster' AND al.LogLabel = 'Job Viewed')  
     )  
     )  
     AND NOT EXISTS (  
      SELECT 1  
      FROM AuditLog al1 WITH (NOLOCK)  
      WHERE al1.MemberTypePrimaryKey = c.CandidateID  
     AND al1.CreatedDate >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))  
     AND al1.LogTypeTableName = 'RequirementMaster'  
     AND al1.LogLabel = 'Applied Job'  
     )  
     AND (  
      @FilterType = 0 OR  
      (@FilterType = 1 AND (Flags.DNC IS NULL OR Flags.DNC = 0)) OR  
      (@FilterType = 2 AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0)) OR  
      (@FilterType = 3 AND (Flags.DNC IS NULL OR Flags.DNC = 0)   
           AND (Flags.UnSubscribedSMS IS NULL OR Flags.UnSubscribedSMS = 0))  
     )  
   ORDER BY CM.ProfileUpdatedOn DESC   
   OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;  
  END  
  END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
        RETURN;  
    END CATCH  
END;

GO

