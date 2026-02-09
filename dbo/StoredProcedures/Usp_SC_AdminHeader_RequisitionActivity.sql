  
    
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_RequisitionActivity]    
-- ===========================================================  
-- | Author        | Date       | Description                                               |  
-- |---------------|------------|-----------------------------------------------------------|  
-- | Haresh Kyada  | 24/06/2024 | Created: Get requirement activity count based on filters |  
-- | Brijesh       | 24/06/2025 | Fixed RW count issue                                     |  
-- | Haresh Kyada  | 06/08/2025 | Added Pfizer ClientID-based conditional filter logic      |  
-- ==========================================================================================  
-- Pfizer ClientID Logic:  
-- 1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
-- 2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
-- 3. Else (for other clients), allow all (1 = 1).  
-- 4. Ensure RM.ClientID = @ClientID always.  
--===========================================================            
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
    DECLARE @PfizerID INT=0  
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1    
  
  
        IF @RequirementID IS NULL SET @RequirementID = 0;            
        IF @StartDate IS NULL SET @StartDate = GETDATE();            
        IF @EndDate IS NULL SET @EndDate = GETDATE();            
    
        SET @StartDate = DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0);                 
        SET @EndDate = DATEADD(ms, 86399997, @EndDate);            
    
         IF @LocationID is null OR @LocationID = '0'          
        OR @LocationID = '' OR @LocationID = '1'          
     BEGIN          
         SET @LocationID = NULL;          
     END;             
    
        DECLARE     
            @OpenReqCount INT = 0,            
            @FilledReqCount INT = 0,    
            @activeReq INT= 0,              
            @OnHoldRequirements INT= 0,            
            @CanceledRequirements INT= 0,       
            @ReqSubmittedTo INT = 0,          
            @ReqInterviewedByIDate INT = 0,          
            @ClosedRequirements INT = 0;    
    
        IF OBJECT_ID('tempdb..#FilteredRequirements') IS NOT NULL    
            DROP TABLE #FilteredRequirements;    
    
        CREATE TABLE #FilteredRequirements (    
            RequirementID INT,    
            DepartmentID INT,    
            ClientID INT,    
            PositionsOpened INT,    
            CreatedDate DATETIME    
        );    
    
        INSERT INTO #FilteredRequirements (RequirementID, DepartmentID, ClientID, PositionsOpened, CreatedDate)    
        SELECT RM.RequirementID, RM.DepartmentID, RM.ClientID, RM.PositionsOpened, RD.CreatedDate    
        FROM dbo.RequirementMaster RM WITH (NOLOCK)    
        INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID    
        LEFT JOIN vw_SC_AdminHeader_RequirementLocation ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID            
        WHERE     
             ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                               
   and  RM.ClientID = @ClientID     
            AND ((@RequirementID = 0) OR RM.RequirementID = @RequirementID)    
            AND ((@DepartmentID = 0) OR RM.DepartmentID = @DepartmentID)    
   AND (@LocationID IS NULL OR ReqLocation.StateID IN (    
            SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ',')    
        ));    
    
        -- Open Requirements    
        SELECT @OpenReqCount = COUNT(RM.RequirementID)    
        FROM #FilteredRequirements RM    
        INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID    
        WHERE     
            RM.CreatedDate BETWEEN @StartDate AND @EndDate    
            AND NOT EXISTS (    
                SELECT 1 FROM RequirementPipelineTxn WITH (NOLOCK)    
                WHERE PipeLinedRequirementID = RM.RequirementID    
            )    
            AND RST.StatusID <> 10;    
    
        -- Filled Requirements    
        SELECT @FilledReqCount = COUNT(RM.RequirementID)    
        FROM #FilteredRequirements RM    
        INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID    
        WHERE EXISTS (    
            SELECT 1 FROM VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)    
            WHERE RST.RequirementID = RM.RequirementID    
                AND RST.StatusID = 4    
                AND RST.CreatedDate BETWEEN @StartDate AND @EndDate    
        );    
    
        -- Active Requirements    
        SELECT @activeReq = COUNT(DISTINCT RM.RequirementID)    
        FROM #FilteredRequirements RM    
        WHERE EXISTS (    
            SELECT 1 FROM VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)    
            WHERE RM.RequirementID = RST.RequirementID    
                AND RST.StatusID = 1    
                AND RST.CreatedDate BETWEEN @StartDate AND @EndDate    
        );    
    
        -- On Hold Requirements    
        SELECT @OnHoldRequirements = COUNT(RM.RequirementID)    
        FROM #FilteredRequirements RM 
		inner join dbo.RequirementMaster RMM WITH (NOLOCK) on RMM.RequirementID = RM.RequirementID 
        WHERE EXISTS (    
            SELECT 1 FROM VW_SC_GetRequirementStatusLog RST WITH (NOLOCK) 
            WHERE RST.RequirementID = RM.RequirementID 
			AND RST.StatusID = CASE 
                            WHEN RMM.CompanyID = 14 THEN 3 
                            ELSE 2
                         END  
                AND RST.CreatedDate BETWEEN @StartDate AND @EndDate    
        );    
    
        -- Canceled Requirements    
        SELECT @CanceledRequirements = COUNT(RM.RequirementID)    
        FROM #FilteredRequirements RM    
        WHERE EXISTS (    
            SELECT 1 FROM VW_SC_GetRequirementStatusLog RST WITH (NOLOCK)    
            WHERE RST.RequirementID = RM.RequirementID    
                AND RST.StatusID = 5    
                AND RST.CreatedDate BETWEEN @StartDate AND @EndDate    
        );    
    
        -- Submitted Requirements    
        SELECT @ReqSubmittedTo = COUNT(DISTINCT RM.RequirementID)    
        FROM #FilteredRequirements RM    
        INNER JOIN VW_SC_AdminHeader_Submission S WITH (NOLOCK)    
            ON S.RequirementID = RM.RequirementID    
            AND S.SubmissionStatus = 2    
       where S.ActionTakenDate BETWEEN @StartDate AND @EndDate;    
    
        -- Interviewed Requirements    
        SELECT @ReqInterviewedByIDate = COUNT(DISTINCT RM.RequirementID)    
        FROM #FilteredRequirements RM    
        INNER JOIN VW_SC_AdminHeader_ScheduledInterview I WITH (NOLOCK)    
            ON I.RequirementID = RM.RequirementID     
        INNER JOIN VW_SC_AdminHeader_Submission S WITH (NOLOCK)    
            ON S.RequirementID = RM.RequirementID AND S.SubmissionStatus = 2     
        WHERE I.InterviewDateTime BETWEEN @StartDate AND @EndDate;    
    
        -- Closed Requirements (uses base tables again)    
        SELECT @ClosedRequirements = COUNT(RM.RequirementID)    
        FROM dbo.RequirementMaster RM WITH (NOLOCK)    
        INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID    
        LEFT JOIN vw_SC_AdminHeader_RequirementLocation ReqLocation WITH (NOLOCK)    
            ON ReqLocation.RequirementID = RM.RequirementID    
        WHERE EXISTS (    
            SELECT 1 FROM VW_GetRequirementStatusLog RST WITH (NOLOCK)    
            WHERE RM.RequirementID = RST.RequirementID   
			 AND RST.StatusID = CASE 
                            WHEN RM.CompanyID = 14 THEN 2 
                            ELSE 3 
                         END  
                AND RST.CreatedDate BETWEEN @StartDate AND @EndDate    
        )    
        AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                               
        and  RM.ClientID = @ClientID     
        AND ((@RequirementID = 0) OR RM.RequirementID = @RequirementID)    
        AND ((@DepartmentID = 0) OR RM.DepartmentID = @DepartmentID)    
        AND (@LocationID IS NULL OR ReqLocation.StateID IN (    
            SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ',')    
        ));    
    
        -- Final Output    
        SELECT      
            @OpenReqCount AS NewRequirements,    
            @FilledReqCount AS FilledRequirements,    
            @OnHoldRequirements AS OnHoldRequirements,    
            @CanceledRequirements AS CanceledRequirements,    
            @activeReq AS ActiveJobCount,    
            @ReqSubmittedTo AS ReqSubmittedTo,    
            @ReqInterviewedByIDate AS ReqInterviewedByIDate,    
            @ClosedRequirements AS ClosedRequirements;    
    
        SET NOCOUNT OFF;    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH    
END;

GO

