CREATE PROCEDURE [dbo].[USP_SC_Report_TalentShowCaseByRecruiter]    
/*--------------------------------------------------------------------------    
    
  exec USP_SC_Report_TalentShowCaseByRecruiter 1,3,'7/17/2025','7/17/2025',0  
------------------------------------------------------------------------------*/    
@CompanyID INT=1,       
@Type INT=0,     --1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range      
@StartDate DATETIME=NULL,       
@EndDate DATETIME=NULL,       
@UserID INT=NULL       
AS      
BEGIN      
    BEGIN TRY      
        
    SET @EndDate = DATEADD(ms, 86399997, @EndDate);   
    IF @Type in(1,2)        
   BEGIN        
    SET @Type=1        
   END        
  ELSE IF @Type in(3,4)        
   BEGIN        
    SET @Type=2        
   END         
  ELSE IF @Type in(5,6)        
   BEGIN        
    SET @Type=3        
   END         
  ELSE IF @Type in(7,8)        
   BEGIN        
    SET @Type=4        
   END                                                      
        ELSE IF @Type in(9,10)        
   BEGIN        
    SET @Type=5        
   END                    
  ELSe         
   BEGIN        
    SET @Type=0        
   END              
                                    
  IF @StartDate is null        
   BEGIN        
    SET @StartDate=GETDATE()        
    SET @EndDate=GETDATE()        
   END     
  DECLARE @PYearStartDate datetime,@PYearEndDate datetime;        
  IF @Type=1         
   BEGIN            
    SET @PYearStartDate=DATEADD (DAY, -1, @StartDate)        
    SET @PYearEndDate=DATEADD (DAY, -1, @EndDate)            
   END          
  ELSE IF @Type=2 --WEEKS        
   BEGIN           
    SET @PYearStartDate=DATEADD(day, -7 ,DATEADD(wk, DATEDIFF(wk,0,@StartDate), -1))        
    SET @PYearEndDate=DATEADD(WK, DATEDIFF(WK,0,@StartDate),-2)        
   END        
   --quater and yea2        
  ELSE IF @Type=3        
   BEGIN        
    SET @PYearStartDate= DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) --First day of previous month        
    SET @PYearEndDate= DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) --Last Day of previous month        
   END        
  ELSE IF @Type=4        
   BEGIN        
    SET @PYearStartDate=DATEADD(QQ, DATEDIFF(QQ,0, Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), 0))),0)        
    SET @PYearEndDate= Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), -1))            
   END        
  ELSE IF @Type=5         
   BEGIN        
    SET @PYearStartDate=DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0)        
    SET @PYearEndDate=DATEADD(s,-1,DATEADD(YY, DATEDIFF(YY,0,DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0))+1,-1))                 
   END        
  ELSE         
   BEGIN        
    declare @dayDiff int=datediff(day,@enddate,@startdate)         
    SET @PYearEndDate=DATEADD(day,-1,@StartDate)                 
    SET @PYearStartDate=DATEADD(day,@dayDiff,@PYearEndDate)            
   END        
--Select @StartDate AS PreviousStartDate,@PrvEndDate AS PreviousEndDate        
SET @EndDate = @PYearEndDate        
SET @StartDate=@PYearStartDate        
SET @EndDate=DATEADD(ms, 86399997,@EndDate)     
    
  
    SELECT     
		t.CreatedBy AS UserID, 
		U.DisplayUserName RecriterName,  
		COUNT(t.CreatedBy) AS TSCcount  
	FROM     CandidateTalentShowCaseHistory t   
	INNER JOIN     UserMaster U WITH (NOLOCK)    ON t.CreatedBy = U.UserID    
	where t.CreatedDate BETWEEN @StartDate AND @EndDate        
	AND (@UserID IS NULL OR @UserID = 0 OR t.CreatedBy = @UserID)  
	GROUP BY t.CreatedBy,U.DisplayUserName  
	ORDER BY TSCcount DESC;   
  
    SELECT distinct      
		T.CandidateID,       
		H.RequirementID,       
		t.CreatedBy    
	FROM CandidateTalentShowCaseHistory t    
	INNER JOIN UserMaster U WITH (NOLOCK)     
		ON t.CreatedBy = U.UserID    
	INNER JOIN dbo.VW_Hired AS H WITH (NOLOCK)  
	ON t.CandidateID = H.CandidateID      
	where  H.CompanyID = @CompanyID      
	AND (@UserID IS NULL OR @UserID = 0 OR t.CreatedBy = @UserID)     
	and  H.ActionTakenDate BETWEEN @StartDate AND @EndDate;  
      
  
   SELECT   
	   T.CandidateID,  
	   T.CreatedBy,  
	   (  
		SELECT STRING_AGG(R.Reason, ', ')  
		FROM STRING_SPLIT(T.TalentShowCaseReasonIDS, ',') AS Split  
		INNER JOIN TalentShowCaseReasonMaster R  
		 ON TRY_CAST(Split.value AS INT) = R.TalentShowCaseReasonMasterID  
		WHERE R.ReasonTypeID = 2  
	   ) AS Reasons  
  FROM CandidateTalentShowCaseHistory T  
  WHERE EXISTS (  
   SELECT 1  
   FROM STRING_SPLIT(T.TalentShowCaseReasonIDS, ',') AS Split  
   INNER JOIN TalentShowCaseReasonMaster R  
    ON TRY_CAST(Split.value AS INT) = R.TalentShowCaseReasonMasterID  
   WHERE R.ReasonTypeID = 2  
  ) AND (@UserID IS NULL OR @UserID = 0 OR t.CreatedBy = @UserID)  
  and T.CreatedDate BETWEEN @StartDate AND @EndDate;    
      
        SET NOCOUNT OFF;      
    END TRY      
    BEGIN CATCH      
        EXECUTE uspErrorHandling ;      
    END CATCH      
END

GO

