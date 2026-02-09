
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_QualifyingStage_TalentPipeline_Backup]       
--===========================================================      
--Author  : Haresh Kyada      
--Updated On : 01/05/2022      
--Description : get the qualify stages count for employer program dahsboard      
--Parameters : Exec [Usp_SC_AdminHeader_QualifyingStage_TalentPipeline] NULL,'01/01/2021','12/31/2021',1,0,0      
--updated on : 06/01/2022      
--===========================================================      
/*----------------------------------------------------------------------------------------------------    
Update History :-    
----------------------------------------------------------------------------------------------------    
SrNo.      UpdatedDate              UpdatedBy                  Description    
1.         26-Apr-2024            Ravisha                    Add CostCenterNumber parameter and change logic as per SA    
2.         05-June-2025            Brijesh                   Pfizer count mis-match issue fixed

----------------------------------------------------------------------------------------------------    
*/    
    
@LocationID VARCHAR(2000) = NULL,      
@StartDate DATETIME= NULL,      
@EndDate DATETIME= NULL,      
@ClientID INT= 0,      
@RequirementID INT= 0,      
@DepartmentID INT=0,      
@CompanyID INT= 0      
AS      
    BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;     
        
   IF @LocationID = 'null'      
   OR @LocationID = '0'      
   OR @LocationID = ''      
   OR @LocationID = '1'      
   BEGIN      
    SET @LocationID = NULL;      
   END;      
    
             DECLARE @tmpLocation TABLE(LocationID INT);      
    
   IF @RequirementID IS NULL      
   BEGIN      
    SET @RequirementID=0      
   END      
   IF(@StartDate IS NULL)      
   BEGIN      
    SET @StartDate=GETDATE()      
   END      
     IF(@EndDate IS NULL)      
   BEGIN      
    SET @EndDate=GETDATE()      
   END      
      
     SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)           
     SET @EndDate = DATEADD(ms, 86399997, @EndDate);      
                  
   IF @CompanyID = 0 OR @CompanyID IS NULL      
   BEGIN      
    SET @CompanyID = 1;      
   END;      
           
   IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )      
                BEGIN      
                    INSERT INTO @tmpLocation(LocationID)      
                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a      
     INNER JOIN statemaster sm WITH(NOLOCK)      
      ON sm.statename=a.data      
                END      
     --       ELSE      
     --           BEGIN      
     --               INSERT INTO @tmpLocation(LocationID)      
     --SELECT StateID FROM StateMAster WITH (NOLOCK)      
     --           END      
      
             DECLARE @Assessment INT = 0,        
       @ReadyToSubmit INT = 0,        
    @Submission INT = 0,       
    @Shortlisted INT = 0,       
    @Interview INT = 0,       
    @SubmissionOnActiveHighPriorityReq INT = 0      
   DECLARE @SupportAgency INT= 0,       
       @TotSupportAgency INT= 0;      
   DECLARE @CandidateCount INT= 0,       
       @TotCandidateCount INT= 0,    
    @SubmissionAvg DECIMAL(10, 2) = 0,    
  @ReqSubmittedTo INT = 0,    
  @CandidateInterview INT  = 0,    
  @ScheduledInterView INT = 0;    
                     
   DECLARE @tblMultipleSelection TABLE(MultipleSelectionID INT, ActionTaken INT, ActionTakenDate DATETIME, SelectionID INT, ActionID INT, CandidateID INT,RequirementID INT)      
        
   INSERT INTO @tblMultipleSelection(MultipleSelectionID, ActionTaken, ActionTakenDate, SelectionID, ActionID, CandidateID, RequirementID)      
    select MS.MultipleSelectionID,MS.ActionTaken,MS.ActionTakenDate,MS.SelectionID,SS.ActionID,S.CandidateID,s.RequirementID      
    FROM MultipleSelection MS WITH (NOLOCK)      
                        INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID            
      LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
      LEFT JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
      LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID      
      LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID      
  LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
      LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
                    WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
                      AND  RM.CompanyID = @CompanyID                              
        and (((@ClientID is not null and @ClientID <> 0 ) and RM.ClientID = @ClientID )              
       OR      
      ((@ClientID is null or @ClientID = 0)  and 1=1))      
                          AND (((@RequirementID IS NULL      
                                 OR @RequirementID = 0)      
                                AND 1 = 1)      
                               OR ((@RequirementID IS NOT NULL      
                                    AND @RequirementID > 0)      
                                   AND RM.RequirementID = @RequirementID))                    
                          AND RST.StatusID <> 7      
         AND ((@LocationID IS NOT NULL      
                                                        AND ReqLocation.CityID IN      
                                                        (      
                                            SELECT CAST(Data AS INT)      
                                                          FROM dbo.Split(@LocationID, ',')      
                                                        )) OR (@LocationID IS NULL AND 1 = 1));    
      
      
   SELECT @Assessment =  COUNT(DISTINCT MS.ActionTaken) FROM @tblMultipleSelection MS       
       INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID      
       WHERE MS.ActionTaken = 2;      
      
   SELECT @ReadyToSubmit = count(0)      
   FROM MultipleSelection MS WITH (NOLOCK)                  
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID            
    LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
    LEFT JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
    LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID      
    LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
	LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
	LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID         
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID      
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID      
   WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate       
    AND RM.ClientID = @ClientID AND  RM.CompanyID = @CompanyID   
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))      
    AND RST.StatusID <> 7              
    AND  MS.ActionTaken = 3  AND SM.SubmissionStatus = 1      
            
   SELECT @Submission =COUNT(0) FROM MultipleSelection MS WITH (NOLOCK)                  
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID            
    LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
    LEFT JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
    LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID      
    LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
	LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
	LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID      
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID      
   WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate       
    AND RM.ClientID = @ClientID AND  RM.CompanyID = @CompanyID  
    AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))      
    AND RST.StatusID <> 7              
    AND  MS.ActionTaken >= 3  AND SM.SubmissionStatus = 2      
      
   --SELECT @Shortlisted = COUNT(DISTINCT MS.ActionTaken) FROM @tblMultipleSelection MS      
   --WHERE MS.ActionTaken = 4      
   -- AND MS.ActionID >= 4      
   -- AND (MS.ActionID NOT IN(8, 9, 10))      
   -- AND (MS.ActionTaken NOT IN(8, 9, 10));      
         
   SELECT @Interview = COUNT(MS.ActionTaken) FROM @tblMultipleSelection MS      
    INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID      
    INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID      
   WHERE MS.ActionTaken >= 5      
    AND (MS.ActionTaken NOT IN(8, 9, 10));      
                  
   --SELECT @SubmissionOnActiveHighPriorityReq = COUNT(DISTINCT MS.ActionTaken)      
   --FROM MultipleSelection AS MS WITH (NOLOCK)      
   -- INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID      
   -- INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID      
   -- INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID      
   -- INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
   -- INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
   -- INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID      
   -- INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
   -- INNER JOIN ( SELECT RequirementID,MAX(PriorityDateFrom) AS PriorityDateFrom,IsPriority      
   --   FROM RequirementPriorityStartDate WITH (NOLOCK)      
   --   WHERE IsPriority = 1      
   --   GROUP BY RequirementID,IsPriority      
   --  ) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = RM.RequirementID      
   -- INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
   --    INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID      
   --             INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID      
   --WHERE MS.ActionTaken = 3      
   -- AND SM.SubmissionStatus = 2      
   -- AND SS.ActionID >= 3      
   -- AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate      
   -- AND RM.ClientID = @ClientID         
   -- AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))            
   -- AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))      
   -- AND RST.StatusID <> 7      
                  
   --Support Agenecy count for admin header      
                  
             --Datewise      
       --      SELECT @SupportAgency = COUNT(DISTINCT CM.CompanyName)      
       --      FROM CompanyMaster CM WITH (NOLOCK)      
       --           LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.CompanyID = CM.CompanyID      
       --                                                     AND UM.RoleID = 3      
       --           INNER JOIN UserSubscription US WITH (NOLOCK) ON US.CompanyID = CM.CompanyID     
       --      WHERE CM.IsActive = 1      
       --            AND CAST(US.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE);      
       ----AND CM.CompanyID NOT IN(1,3858,1578,1579);      
       --      --Total      
       --      SELECT @TotSupportAgency = COUNT(DISTINCT CM.CompanyName)      
       --      FROM CompanyMaster CM WITH (NOLOCK)      
       --           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.CompanyID = CM.CompanyID      
       --                                                     AND UM.RoleID = 3      
       --           INNER JOIN UserSubscription US WITH (NOLOCK) ON US.CompanyID = CM.CompanyID      
       --      WHERE CM.IsActive = 1; --AND CM.CompanyID NOT IN(1,3858,1578,1579);      
      
             --end of support aganecy count for admin header      
                   
    --Candidate Count for Support Agency      
                   
             --Datewise      
    --         SELECT @CandidateCount = COUNT(DISTINCT cm.candidateID)      
    --         FROM @tblMultipleSelection MS       
    -- INNER JOIN [vw_SC_CandidateBasicDetail] CM WITH (NOLOCK) ON MS.CandidateID = CM.CandidateID      
    -- INNER JOIN CandidateMaster canM WITH (NOLOCK) ON canM.CandidateID = CM.CandidateID      
    -- LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID      
    -- INNER JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID      
    --         WHERE canM.CreatedDate BETWEEN @StartDate AND @EndDate                        
    --            AND NOT EXISTS(SELECT CandidateID FROM vw_SC_HiredCandidateList a WHERE a.CandidateID = CM.CandidateID)      
    --            AND NOT EXISTS(SELECT CandidateID FROM [vw_SC_FlagCandidateList] a1 WHERE a1.CandidateID = Cm.CandidateID)      
    --AND NOT EXISTS ( -- hide direct hired or convert to perm candidates added by Vaibhavi on 16 Apr 2020 for Point 10 : requested by SourceAbled Data Integrity       
    -- SELECT CandidateID FROM vw_SC_DirectHiredOrConvertToPermCandidateList a WHERE a.CandidateID = CM.CandidateID )      
    --AND NOT EXISTS (SELECT CandidateID FROM [dbo].[vw_SC_NotSpecialNeedsCandidates] a WHERE a.CandidateId = CM.CandidateID)      
    --         --Total      
    --         SELECT @TotCandidateCount = COUNT(DISTINCT cm.candidateID)      
    --         FROM @tblMultipleSelection MS       
    --INNER JOIN [vw_SC_CandidateBasicDetail] CM WITH (NOLOCK) ON MS.CandidateID = CM.CandidateID      
    --INNER JOIN CandidateMaster canM WITH (NOLOCK) ON canM.CandidateID = CM.CandidateID      
    --LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID      
    --INNER JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID      
    --         WHERE NOT EXISTS (SELECT CandidateID FROM vw_SC_HiredCandidateList a WHERE a.CandidateID = CM.CandidateID)      
    --            AND NOT EXISTS(SELECT CandidateID FROM [vw_SC_FlagCandidateList] a1 WHERE a1.CandidateID = Cm.CandidateID)      
    --            AND NOT EXISTS ( -- hide direct hired or convert to perm candidates added by Vaibhavi on 16 Apr 2020 for Point 10 : requested by SourceAbled Data Integrity       
    -- SELECT CandidateID FROM vw_SC_DirectHiredOrConvertToPermCandidateList a WHERE a.CandidateID = CM.CandidateID)      
    --            AND NOT EXISTS(SELECT CandidateID FROM [dbo].[vw_SC_NotSpecialNeedsCandidates] a WHERE a.CandidateId = CM.CandidateID);      
      
    
 SELECT @ReqSubmittedTo = COUNT(distinct RM.RequirementID)      
            FROM  @tblMultipleSelection MS       
    INNER JOIN [dbo].[VW_Submission] S ON S.MultipleSelectionID =MS.MultipleSelectionID AND S.SubmissionStatus = 2      
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID =RM.RequirementID;     
    
     
  IF @ReqSubmittedTo <> 0      
    BEGIN      
     SELECT @SubmissionAvg = CAST(ROUND(CAST(@Submission AS DECIMAL) / CAST(@ReqSubmittedTo AS DECIMAL), 2) AS DECIMAL(10, 2))      
    END    
     SELECT @CandidateInterview = COUNT(MS.MultipleSelectionID)      
            FROM (      
   select MAX(MS.MultipleSelectionID) AS MultipleSelectionID      
   FROM       
    @tblMultipleSelection MS       
     INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID      
              INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID      
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID =MS.CandidateID      
      WHERE MS.ActionTaken = 5      
                   --AND MS.ActionID = 5      
                   --AND (MS.ActionTaken NOT IN(8, 9, 10))      
    GROUP BY MS.CandidateID,MS.RequirementID      
   ) AS MS;     
    
   SELECT @ScheduledInterview = COUNT(I.InterviewID)      
        FROM [dbo].VW_SC_AdminHeader_ScheduledInterview I WITH(NOLOCK)      
        LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = I.RequirementID      
        LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = I.CandidateID      
      LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
      LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
        WHERE I.InterviewDateTime BETWEEN @StartDate AND @EndDate      
                          AND RM.CompanyID = @CompanyID                               
        and (((@ClientID is not null and @ClientID <> 0  ) and RM.ClientID = @ClientID )              
       OR      
      ((@ClientID is null or @ClientID = 0)  and 1=1))      
                          AND (((@RequirementID IS NULL      
                                 OR @RequirementID = 0)      
                                AND 1 = 1)      
                               OR ((@RequirementID IS NOT NULL      
                                    AND @RequirementID > 0)      
                                   AND I.RequirementID = @RequirementID))                    
       AND RST.StatusID <> 7      
         AND ((@LocationID IS NOT NULL      
                                                        AND ReqLocation.CityID IN      
                                                        (      
                                            SELECT CAST(Data AS INT)      
      FROM dbo.Split(@LocationID, ',')      
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  ;     
    --End of Candidate Count       
    Select @Assessment AS 'Assessment',      
                    @ReadyToSubmit AS 'ReadyToSubmit',          
                    @Submission AS 'Submission',      
                    @SubmissionOnActiveHighPriorityReq AS SubmissionOnActiveHighPriorityReq,      
                    @Shortlisted AS 'Shortlisted',      
                    @Interview AS 'Interview',      
     @TotCandidateCount AS TotCandidateCount,      
     @TotSupportAgency AS TotalSupportAgency,      
                    @CandidateCount AS TotalCandidateForSupportAgency,      
     @SupportAgency AS SupportAgency,    
  @SubmissionAvg AS SubmissionAvg,    
  @CandidateInterview AS CandidateInterview,    
  @ScheduledInterview AS ScheduledInterview ;    
                          
     SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

