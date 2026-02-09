
CREATE PROCEDURE [dbo].[Usp_AdminHeader_QualifyingStage_TalentPipeline_Client]   
/*  
--===========================================================  
--Author  : Brijesh  
--Updated On : 16/02/2024  
--Description : Get detail of Admin Header...  
  
Srno.         Updated By        Updated On          Commment  
1.    Brijesh   01-Mar-2024   Submission avg related issue resolved  
2.    Brijesh   27-Jun-2024   CAB 10587(add department filter)  
*/  
--DECLARE   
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
             SET @EndDate = DATEADD(ms, 86399997, @EndDate);  
              
             IF @LocationID = 'null'  
                OR @LocationID = '0'  
                OR @LocationID = ''  
                OR @LocationID = '1'  
                 BEGIN  
                     SET @LocationID = NULL;  
                 END;  
  
      --       DECLARE @tmpLocation TABLE(LocationID INT);  
      --        IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )      
      --          BEGIN      
      --              INSERT INTO @tmpLocation(LocationID)      
      --              SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a      
					 --INNER JOIN statemaster sm WITH(NOLOCK) ON sm.statename=a.data      
      --          END   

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
      @ReqSubmittedTo INT = 0,  
      @SubmissionAvg DECIMAL(10, 2) = 0,  
      @CandidateInterview INT  = 0,  
      @ScheduledInterView INT = 0;  
                 
       DECLARE @tblMultipleSelection TABLE(MultipleSelectionID INT, ActionTaken INT, ActionTakenDate DATETIME, SelectionID INT, ActionID INT, CandidateID INT, RequirementID INT)  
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
                    WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate  
                          AND RM.CompanyID = @CompanyID                           
        and  RM.ClientID = @ClientID         
     
                          AND (((@RequirementID IS NULL  
                                 OR @RequirementID = 0)  
                                AND 1 = 1)  
                               OR ((@RequirementID IS NOT NULL  
                                    AND @RequirementID > 0)  
                                   AND RM.RequirementID = @RequirementID))                
                          AND RST.StatusID <> 7  
         AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN  
                                                        (  
                                            SELECT CAST(Data AS INT)  
                                                          FROM dbo.Split(@LocationID, ',')  
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  ; 
               
  
  DECLARE @tblMultipleSelection1 TABLE(MultipleSelectionID INT, ActionTaken INT, ActionTakenDate DATETIME, SelectionID INT, ActionID INT, CandidateID INT)  
  INSERT INTO @tblMultipleSelection1(MultipleSelectionID, ActionTaken, ActionTakenDate, SelectionID, ActionID, CandidateID)  
  select MS.MultipleSelectionID,MS.ActionTaken,MS.ActionTakenDate,MS.SelectionID,SS.ActionID,S.CandidateID  
    FROM MultipleSelection MS WITH (NOLOCK)  
                        INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID        
      LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
      LEFT JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
      LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
      LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
      LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
      --LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID     
                    WHERE RM.CompanyID = @CompanyID                           
        and  RM.ClientID = @ClientID     
                          AND (((@RequirementID IS NULL  
                                 OR @RequirementID = 0)  
                                AND 1 = 1)  
                               OR ((@RequirementID IS NOT NULL  
                                    AND @RequirementID > 0)  
                                   AND RM.RequirementID = @RequirementID))                
                          AND RST.StatusID <> 7 AND ((@LocationID IS NOT NULL  
                                                        AND ReqLocation.StateID IN  
                                                        (  
                                            SELECT CAST(Data AS INT)  
                               FROM dbo.Split(@LocationID, ',')  
                                                        )) OR (@LocationID IS NULL AND 1 = 1)) 
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR   
     ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1));  
  
        SELECT @Assessment =  COUNT(DISTINCT MS.MultipleSelectionID) FROM @tblMultipleSelection MS    
  WHERE MS.ActionTaken = 2;  
  
  SELECT @ReadyToSubmit = COUNT(DISTINCT MS.MultipleSelectionID)FROM @tblMultipleSelection MS   
   INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
            INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
  WHERE(MS.ActionTaken = 3) AND (SM.SubmissionStatus = 1);  
        
       SELECT @Submission = COUNT(DISTINCT MS.MultipleSelectionID) FROM @tblMultipleSelection MS  
                  INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
               WHERE MS.ActionTaken = 3  
                   AND SM.SubmissionStatus = 2  
                   --AND MS.ActionID = 3;  
  -- SUBMISSION AVERAGE - CAB 10215 START  
     
   SELECT @ReqSubmittedTo = COUNT(distinct RM.RequirementID)  
            FROM  @tblMultipleSelection MS   
    INNER JOIN [dbo].[VW_Submission] S ON S.MultipleSelectionID =MS.MultipleSelectionID AND S.SubmissionStatus = 2  
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID =RM.RequirementID;  
  
      
   IF @ReqSubmittedTo <> 0  
    BEGIN  
     SELECT @SubmissionAvg = CAST(ROUND(CAST(@Submission AS DECIMAL) / CAST(@ReqSubmittedTo AS DECIMAL), 2) AS DECIMAL(10, 2))  
    END  
  
  
  -- Cab 10215 Candidate Interviwed  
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
        FROM [dbo].VW_ScheduledInterview I WITH(NOLOCK)  
        LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = I.RequirementID  
        LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = I.CandidateID  
      LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
        WHERE I.InterviewDateTime BETWEEN @StartDate AND @EndDate  
                          AND ((@CompanyID <= 1  
                                AND 1 = 1)  
                               OR (@CompanyID > 1  
                                   AND RM.CompanyID = @CompanyID))                           
        and (((@ClientID is not null and @ClientID <> 0 and @ClientID <> 110 ) and RM.ClientID = @ClientID )          
       OR  
      ((@ClientID is null or @ClientID = 0) and RM.ClientID <> 110 and 1=1))  
                          AND (((@RequirementID IS NULL  
                                 OR @RequirementID = 0)  
                                AND 1 = 1)  
                               OR ((@RequirementID IS NOT NULL  
                                    AND @RequirementID > 0)  
                                   AND I.RequirementID = @RequirementID))                
       AND RST.StatusID <> 7  
         AND ((@LocationID IS NOT NULL  
                                                        AND ReqLocation.StateID IN  
                                                        (  
                                            SELECT CAST(Data AS INT)  
                                                          FROM dbo.Split(@LocationID, ',')  
                                                        )) OR (@LocationID IS NULL AND 1 = 1))   
              
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR   
     ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1));  
    
  -- Cab 10215 Candidate Interviwedend  
  -- SUBMISSION AVERAGE - CAB 10215 END  
       SELECT @Shortlisted = COUNT(DISTINCT MS.MultipleSelectionID) FROM @tblMultipleSelection1 MS  
     INNER JOIN dbo.ShortListedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID  
              WHERE MS.ActionTaken = 4  
                   AND MS.ActionID = 4  
                   --AND (MS.ActionID NOT IN(8, 9, 10))  
                   --AND (MS.ActionTaken NOT IN(8, 9, 10))  
       ;  
     
    SELECT @Interview = COUNT(DISTINCT MS.MultipleSelectionID) FROM @tblMultipleSelection MS  
                  INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID  
               WHERE MS.ActionTaken = 5  
                   AND MS.ActionID = 5  
                   --AND (MS.ActionTaken NOT IN(8, 9, 10))  
       ;  
              
 SELECT @SubmissionOnActiveHighPriorityReq = COUNT(DISTINCT MS.MultipleSelectionID)  
             FROM MultipleSelection AS MS WITH (NOLOCK)  
                  INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
                  INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
                  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID  
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID  
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID  
                  INNER JOIN  
             (  
                 SELECT RequirementID,  
                        MAX(PriorityDateFrom) AS PriorityDateFrom,  
                        IsPriority  
                 FROM RequirementPriorityStartDate WITH (NOLOCK)  
                 WHERE IsPriority = 1  
                 GROUP BY RequirementID,  
                          IsPriority  
             ) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = RM.RequirementID  
			 LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
             WHERE MS.ActionTaken = 3  
                   AND SM.SubmissionStatus = 2  
                   --AND SS.ActionID = 3  
                   AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate  
                   AND ((@CompanyID = 1  
                         AND 1 = 1)  
                        OR (@CompanyID > 1  
        AND S.CompanyID = @CompanyID))    
       and (((@ClientID is not null and @ClientID <> 0 and @ClientID <> 110 ) and RM.ClientID = @ClientID )          
       OR  
      ((@ClientID is null or @ClientID = 0) and RM.ClientID <> 110 and 1=1))  
                   AND (((@RequirementID IS NULL  
                          OR @RequirementID = 0)  
                         AND 1 = 1)  
                        OR ((@RequirementID IS NOT NULL  
                             AND @RequirementID > 0)  
                            AND RM.RequirementID = @RequirementID))         
                   AND RST.StatusID <> 7 AND ((@LocationID IS NOT NULL  
                                                        AND ReqLocation.StateID IN  
                   (  
                                            SELECT CAST(Data AS INT)  
                                                          FROM dbo.Split(@LocationID, ',')  
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR   
     ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1));  
              
                         --Support Agenecy count for admin header  
              
             --Datewise  
             SELECT @SupportAgency = COUNT(DISTINCT CM.CompanyName)  
             FROM CompanyMaster CM WITH (NOLOCK)  
          INNER JOIN UserMaster X WITH(NOLOCK) ON X.CompanyID = CM.CompanyID  
          INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = X.RoleID AND companyusertypeid in (3,4)    
          INNER JOIN UserSubscription US WITH (NOLOCK) ON US.CompanyID = CM.CompanyID                               
          LEFT OUTER JOIN (SELECT address.CityName, address.StateName, cct.CompanyID FROM CompanyContactTxn cct WITH (NOLOCK)  
          INNER JOIN vw_AddressDetail address WITH(NOLOCK) ON address.AddressID = cct.AddressID  
          ) cct ON cct.CompanyID = CM.CompanyID  
             WHERE CM.IsActive = 1  
                   --AND CAST(CM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
       AND CM.CompanyID <> 1;  
       --AND CM.CompanyID NOT IN(1,3858,1578,1579);  
  
             --Total  
             SELECT @TotSupportAgency = COUNT(DISTINCT CM.CompanyName)  
             FROM CompanyMaster CM WITH (NOLOCK)  
          INNER JOIN UserMaster X WITH(NOLOCK) ON X.CompanyID = CM.CompanyID  
          INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = X.RoleID AND companyusertypeid in (3,4)    
          INNER JOIN UserSubscription US WITH (NOLOCK) ON US.CompanyID = CM.CompanyID                               
          LEFT OUTER JOIN (SELECT address.CityName, address.StateName, cct.CompanyID FROM CompanyContactTxn cct WITH (NOLOCK)  
          INNER JOIN vw_AddressDetail address WITH(NOLOCK) ON address.AddressID = cct.AddressID  
          ) cct ON cct.CompanyID = CM.CompanyID  
             WHERE   
    --CAST(CM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
    --AND   
    CM.CompanyID <> 1; --AND CM.CompanyID NOT IN(1,3858,1578,1579);  
  
             --end of support aganecy count for admin header  
             --Candidate Count for Support Agency  
               
             --Datewise  
             SELECT @CandidateCount = COUNT(DISTINCT canM.candidateID)  
             FROM CandidateMaster canM WITH (NOLOCK)  
    LEFT JOIN vw_ReferredCandidates rc WITH (NOLOCK) ON rc.CandidateID = canM.CandidateID --Brijesh on 24.02.2023 to fix Count mismatch when client selected  
             WHERE   
    --CAST(canM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)    
                   --AND   
       --------------------------------------Commented By Kunal-------------------------------  
       --NOT EXISTS  
       --      (  
       --          SELECT CandidateID  
       --          FROM vw_HiredCandidateList a WITH(NOLOCK)  
       --          WHERE a.CandidateID = canM.CandidateID  
       --      )  
    ----------------------------------------------------------------------------------------------------  
    -----------------------------Added By Kunal--------------------------------------------------------  
    NOT EXISTS (  
     SELECT 1  
     FROM vw_Hired hc WITH (NOLOCK)  
     INNER JOIN Selection S WITH(NOLOCK) ON hc.Requirementid=S.Requirementid  
     WHERE hc.CandidateID = canM.CandidateID  And EmploymentProjectStatusMasterID IN(1,9,11) AND ActionTaken=7)  
    -----------------------------------------------------------------------------------------------------  
                   AND NOT EXISTS  
             (  
                 SELECT CandidateID  
                 FROM [vw_FlagCandidateList] a1 WITH(NOLOCK)  
               WHERE a1.CandidateID = canM.CandidateID  
             )  
                   AND NOT EXISTS  
             ( -- hide direct hired or convert to perm candidates added by Vaibhavi on 16 Apr 2020 for Point 10 : requested by SourceAbled Data Integrity   
                 SELECT CandidateID  
                 FROM vw_DirectHiredOrConvertToPermCandidateList a WITH(NOLOCK)  
                 WHERE a.CandidateID = canM.CandidateID  
             )  
                   AND NOT EXISTS  
             (  
                 SELECT CandidateID  
                 FROM [dbo].[vw_NotSpecialNeedsCandidates] a WITH(NOLOCK)  
                 WHERE a.CandidateId = canM.CandidateID  
             )   
     --Brijesh on 24.02.2023 to fix Count mismatch when client selected  
    AND (  
    (canM.OtherClientJobRestrictTime is null and 1=1)   
    OR ((( @ClientID > 0) AND   
    (canM.OtherClientJobRestrictTime is not null AND (CAST(GETDATE() AS DATE) < CAST(canM.OtherClientJobRestrictTime AS DATE) AND rc.ClientID = @ClientID )))  
    ) OR   
    ((@ClientID = 0 OR @ClientID IS NULL) and 1 = 1))  
     --End Brijesh on 24.02.2023  
    ;  
  
             --Total  
             SELECT @TotCandidateCount = COUNT(DISTINCT canM.candidateID)  
             FROM CandidateMaster canM WITH(NOLOCK)   
    --WHERE CAST(canM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE);  
  
             --End of Candidate Count   
      
             Select @Assessment AS 'Assessment',  
                    @ReadyToSubmit AS 'ReadyToSubmit',      
                    @Submission AS 'Submission',  
                    @SubmissionOnActiveHighPriorityReq AS SubmissionOnActiveHighPriorityReq,  
                    @Shortlisted AS 'Shortlisted',  
                    @Interview AS 'Interview',  
     @TotCandidateCount AS TotCandidateCount,  
     @TotSupportAgency AS TotSupportAgency,  
                    @CandidateCount AS CandidateCount,  
     @SupportAgency AS SupportAgency,  
                    @SubmissionAvg AS SubmissionAvg,  
     @CandidateInterview AS CandidateInterview,  
     @ScheduledInterview AS ScheduledInterview;  
     SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

