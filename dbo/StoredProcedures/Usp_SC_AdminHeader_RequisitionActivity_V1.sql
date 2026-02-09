  
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_RequisitionActivity_V1]   
--===========================================================        
--Author  : Haresh Kyada        
--Updated On : 01/05/2022        
--Description : get the requirement activity count based on client        
--Parameters : Exec [Usp_SC_AdminHeader_RequisitionActivity_V1] NULL,'01/01/2025','12/31/2025',227,0,0,14        
--===========================================================        
/*----------------------------------------------------------------------------------------------------      
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.      UpdatedDate              UpdatedBy                  Description      
1.         13-May-2024            Ravisha                    Change logic as per SA      
----------------------------------------------------------------------------------------------------      
*/      
@LocationID VARCHAR(2000)= NULL,        
@StartDate DATETIME= null,        
@EndDate DATETIME= null,        
@ClientID INT=0,        
@RequirementID INT= 0,        
@DepartmentID INT=0,        
@CompanyID INT=0        
AS        
     BEGIN        
         BEGIN TRY        
			SET NOCOUNT ON;        
			      
			DECLARE @OpenReqCount INT = 0,        
			@FilledReqCount INT = 0,
			@activeReq INT= 0,          
			@OnHoldRequirements INT= 0,        
			@CanceledRequirements INT= 0,   
			@ReqSubmittedTo INT = 0,      
			@ReqInterviewedByIDate INT = 0,      
			@ClosedRequirements INT = 0;        
			   

	  IF @LocationID is null OR @LocationID = '0'      
        OR @LocationID = '' OR @LocationID = '1'      
    BEGIN      
        SET @LocationID = NULL;      
    END;     
                   
    --DECLARE @tmpLocation TABLE(LocationID INT);  
	--IF OBJECT_ID('tempdb..#tmpLocation') IS NOT NULL DROP TABLE #tmpLocation;
	--CREATE TABLE #tmpLocation (LocationID INT PRIMARY KEY);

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
       
--           IF(@LocationID IS NOT NULL and @LocationID <> '' )      
--                BEGIN      
--                    INSERT INTO #tmpLocation(LocationID)      
--                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a      
--     INNER JOIN statemaster sm WITH(NOLOCK)      
--      ON sm.statename=a.data      
--                END      
--            ELSE      
--                BEGIN      
--                    INSERT INTO #tmpLocation(LocationID)      
--      select Rl.StateID from RequirementMaster RM WITH(NOLOCK)
--INNER JOIN vw_RequirementLocation RL WITH(NOLOCK)
--ON RL.RequirementID = RM.RequirementID 
--where RM.ClientID = @ClientID and RM.CompanyID = @CompanyID AND RL.StateID <> 0
--GROUP BY RL.StateID     
--                END      
                 
   SELECT @OpenReqCount = COUNT(RM.RequirementID)      
    FROM dbo.RequirementMaster RM WITH (NOLOCK)      
     INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID AND RST.StatusID <> 10      
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
     LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
      
    WHERE RD.CreatedDate >= @StartDate AND  RD.CreatedDate <= @EndDate      
     AND RM.ClientID = @ClientID              
     AND NOT EXISTS(SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK) WHERE PipeLinedRequirementID = RM.RequirementID)                                                        
	 AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
	  AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))      
     AND ((@RequirementID = 0 AND 1 = 1)      
      OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))  
	 AND RM.CompanyID = @CompanyID;
         
    SELECT @FilledReqCount = COUNT(RM.RequirementID)      
             FROM dbo.RequirementMaster RM WITH (NOLOCK)      
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
                  LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
             WHERE EXISTS (SELECT 1 from VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)       
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID = 4 AND       
      CONVERT(DATE, RST.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RST.CreatedDate))       
     AND CONVERT(DATE, ISNULL(@EndDate, RST.CreatedDate)))      
     AND RM.ClientID = @ClientID
                  AND (((@RequirementID IS NULL OR @RequirementID = 0) AND 1 = 1)      
                       OR ((@RequirementID IS NOT NULL AND @RequirementID > 0)AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
	  AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;     
               
             SELECT @activeReq = COUNT(DISTINCT RM.RequirementID)      
             FROM dbo.RequirementMaster RM WITH (NOLOCK)      
         --INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
                  WHERE EXISTS (SELECT 1 from VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)       
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID = 1 AND       
      (CONVERT(DATE, RST.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RST.CreatedDate))       
     AND CONVERT(DATE, ISNULL(@EndDate, RST.CreatedDate)))) AND      
             RM.CompanyID = @CompanyID      
                  AND RM.ClientID = @ClientID      
          AND (((@RequirementID IS NULL      
                         OR @RequirementID = 0)      
                        AND 1 = 1)      
                       OR ((@RequirementID IS NOT NULL      
                            AND @RequirementID > 0)      
                           AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
				  AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID));
                   
          
            SELECT @OnHoldRequirements = COUNT(RM.RequirementID)      
             FROM dbo.RequirementMaster RM WITH (NOLOCK)      
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
                  LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
             WHERE      
 EXISTS (SELECT 1 from VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)       
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID = 2 AND       
        CONVERT(DATE, RST.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RST.CreatedDate))       
     AND CONVERT(DATE, ISNULL(@EndDate, RST.CreatedDate))) AND      
    RM.ClientID = @ClientID     
                  AND (((@RequirementID IS NULL      
                         OR @RequirementID = 0)      
                        AND 1 = 1)      
                       OR ((@RequirementID IS NOT NULL      
                            AND @RequirementID > 0)      
                           AND RM.RequirementID = @RequirementID))      
         AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
            )) OR (@LocationID IS NULL AND 1 = 1)) AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;      
                  
             
            --Canceled Status      
            --Canceled Requirements      
             SELECT @CanceledRequirements = COUNT(RM.RequirementID)      
             FROM dbo.RequirementMaster RM WITH (NOLOCK)      
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
                  LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
            WHERE EXISTS (SELECT 1 from VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)       
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID = 5 AND       
      CONVERT(DATE, RST.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RST.CreatedDate))       
     AND CONVERT(DATE, ISNULL(@EndDate, RST.CreatedDate)))      
                  AND RM.ClientID = @ClientID      
                  AND (((@RequirementID IS NULL      
                         OR @RequirementID = 0)      
                        AND 1 = 1)      
                       OR ((@RequirementID IS NOT NULL      
                            AND @RequirementID > 0)      
                           AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
				  AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;     
      
       
   SELECT @ReqSubmittedTo = COUNT(distinct RM.RequirementID)      
            FROM  RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN [dbo].[VW_SC_AdminHeader_SUBMISSION] S WITH(NOLOCK) ON S.RequirementID =RM.RequirementID AND CAST(S.ActionTakenDate AS DATE)       
    BETWEEN CAST(ISNULL(@StartDate, S.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, S.ActionTakenDate) AS DATE) AND S.SubmissionStatus = 2      
             LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
             WHERE ClientID = @ClientID     
                   AND (((@RequirementID IS NULL      
                          OR @RequirementID = 0)      
                         AND 1 = 1)      
                        OR ((@RequirementID IS NOT NULL      
                             AND @RequirementID > 0)      
                            AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                            AND ReqLocation.StateID IN      
                            (      
                SELECT CAST(Data AS INT)      
                              FROM dbo.Split(@LocationID, ',')      
                            )) OR (@LocationID IS NULL AND 1 = 1))
							AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;    
    
 SELECT @ReqInterviewedByIDate = COUNT(distinct RM.RequirementID)      
   FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN [dbo].[VW_SC_AdminHeader_ScheduledInterview] I WITH(NOLOCK) ON I.RequirementID =RM.RequirementID --AND I.InterviewResultID = 3      
     AND CAST(I.InterviewDateTime AS DATE)       
    BETWEEN CAST(ISNULL(@StartDate, I.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, I.InterviewDateTime) AS DATE)      
    INNER JOIN [dbo].[VW_SC_AdminHeader_Submission] S ON S.RequirementID =RM.RequirementID AND S.SubmissionStatus = 2      
    LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
			 INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID        
             WHERE       
     ClientID = @ClientID      --AND RST.StatusID <> 10
                   AND (((@RequirementID IS NULL      
                          OR @RequirementID = 0)      
                         AND 1 = 1)      
                        OR ((@RequirementID IS NOT NULL      
                             AND @RequirementID > 0)      
                            AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                            AND ReqLocation.StateID IN      
                            (      
                SELECT CAST(Data AS INT)      
                              FROM dbo.Split(@LocationID, ',')      
                            )) OR (@LocationID IS NULL AND 1 = 1))
							AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;     
           
  --closed requirements    
  SELECT @ClosedRequirements = COUNT(RM.RequirementID)      
             FROM dbo.RequirementMaster RM WITH (NOLOCK)      
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID      
                  LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
            WHERE EXISTS (SELECT 1 from VW_GetRequirementStatusLog RST WITH (NOLOCK)       
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID = 3  AND       
     CONVERT(DATE, RST.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RST.CreatedDate))       
     AND CONVERT(DATE, ISNULL(@EndDate, RST.CreatedDate)))      
                  AND RM.ClientID = @ClientID      
                  AND (((@RequirementID IS NULL      
                  OR @RequirementID = 0)      
                        AND 1 = 1)      
                       OR ((@RequirementID IS NOT NULL      
                            AND @RequirementID > 0)      
                           AND RM.RequirementID = @RequirementID)) AND ((@LocationID IS NOT NULL      
                  AND ReqLocation.StateID IN      
                  (      
     SELECT CAST(Data AS INT)      
                    FROM dbo.Split(@LocationID, ',')      
                  )) OR (@LocationID IS NULL AND 1 = 1))
				  AND ((@DepartmentID = 0 AND 1 = 1)      
      OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))     
	 AND RM.CompanyID = @CompanyID;      
      
   SELECT  @OpenReqCount AS NewRequirements,     --keep                          
				@FilledReqCount AS FilledRequirements,     --keep                       
				@OnHoldRequirements AS OnHoldRequirements,      --keep                       
				@CanceledRequirements AS CanceledRequirements,      --keep                    
				@activeReq AS ActiveJobCount,    --keep    
				@ReqSubmittedTo AS ReqSubmittedTo,    --keep  
				@ReqInterviewedByIDate AS ReqInterviewedByIDate,    --keep  
				@ClosedRequirements AS ClosedRequirements ;    --keep   
    

     SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC uspErrorHandling;        
         END CATCH;        
     END;

GO

