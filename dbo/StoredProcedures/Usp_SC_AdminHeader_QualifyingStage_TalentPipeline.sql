
  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_QualifyingStage_TalentPipeline]     
/*    
============================================================================================    
Author      : Brijesh    
Created On  : 16/02/2024    
Description : Get detail of Admin Header    
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
| SrNo | UpdatedDate | UpdatedBy     | Description                                              |
|------|-------------|---------------|----------------------------------------------------------|
| 1    | 01/03/2024  | Brijesh       | Submission avg related issue resolved                    |
| 2    | 27/06/2024  | Brijesh       | CAB 10587 (added department filter)                      |
| 3    | 06/06/2025  | Brijesh       | Pfizer dashboard issue resolved                          |
| 4    | 06/08/2025  | Haresh Kyada  | Added Pfizer ClientID-based conditional filter logic     |

Pfizer ClientID Logic:
1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
3. Else (for other clients), allow all (1 = 1).
4. Ensure RM.ClientID = @ClientID always.
============================================================================================*/

--DECLARE     
@LocationID VARCHAR(2000) = NULL,        
@StartDate     DATETIME     = null,--'01/01/2025',    
@EndDate     DATETIME     =  null,--'12/31/2025',        
@ClientID INT= 0,--227,        
@RequirementID INT= 0,        
@DepartmentID INT=0,        
@CompanyID INT=0--14    
AS    
    BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             SET @EndDate = DATEADD(ms, 86399997, @EndDate);    
             
			 DECLARE @PfizerID INT=0
			 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  
	
             IF @LocationID = 'null'    
                OR @LocationID = '0'    
                OR @LocationID = ''    
                OR @LocationID = '1'    
                 BEGIN    
                     SET @LocationID = NULL;    
                 END;    
    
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
                          AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID           
       
                          AND (((@RequirementID IS NULL    
                                 OR @RequirementID = 0)    
                                AND 1 = 1)    
                               OR ((@RequirementID IS NOT NULL    
                                    AND @RequirementID > 0)    
                                   AND RM.RequirementID = @RequirementID))                  
                          AND RST.StatusID <> 10    
         AND ((@LocationID IS NOT NULL AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))  ;   
                 
    
  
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
    GROUP BY MS.CandidateID,MS.RequirementID    
   ) AS MS;    
    
  SELECT @ScheduledInterview = COUNT(I.InterviewID)    
        FROM [dbo].VW_ScheduledInterview I WITH(NOLOCK)    
        LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = I.RequirementID    
        LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = I.CandidateID    
      LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID        
        WHERE I.InterviewDateTime BETWEEN @StartDate AND @EndDate    
                          AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                            
						  and RM.ClientID = @ClientID 
                          AND (((@RequirementID IS NULL    
                                 OR @RequirementID = 0)    
                                AND 1 = 1)    
                               OR ((@RequirementID IS NOT NULL    
                                    AND @RequirementID > 0)    
                                   AND I.RequirementID = @RequirementID))                  
       AND RST.StatusID <> 10    
         AND ((@LocationID IS NOT NULL    
                                                        AND ReqLocation.StateID IN    
                                                        (    
                                            SELECT CAST(Data AS INT)    
                                                          FROM dbo.Split(@LocationID, ',')    
                                                        )) OR (@LocationID IS NULL AND 1 = 1))     
                
     AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND RM.DepartmentID = @DepartmentID) OR     
     ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1));    
       
    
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

