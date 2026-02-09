/*           
Author       : Final Patel          
Created ON   : 12-01-2026          
Description  : Retrieves candidate details based on CombinationIDFor JobSeeker Candidate Group      
Parameters   : @CombinationID (INT) - Specifies the unique of CombinationId for fetch CandidateGrooup and CallPurpose       
      @CompanyID (INT)        
               @PageNo (INT) - The page number to retrieve (1-based index)         
               @PageSize (INT) - The number of records per page         
               @TotalCount (INT OUTPUT) - Returns the total number of rows for the query         
               @FilterType (INT) - Filter for DNC and UnSubscribedSMS:         
                   0 = No filter (default), 1 = IsDNC=0, 2 = UnSubscribedSMS=0, 3 = Both IsDNC=0 and UnSubscribedSMS=0   
*/    
CREATE PROCEDURE dbo.Beta_usp_Get_CandidateConnect_Details  
(  
    @CombinationID INT,  
    @CompanyID INT,  
    @PageNo INT,  
    @PageSize INT,  
    @TotalCount INT OUTPUT,  
    @FilterType INT,  
    @FromDate DATE = NULL,  
    @ToDate DATE = NULL  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @CandidateGroup INT, @CallPurpose INT;  
  
    SELECT  
        @CandidateGroup = CandidateGroup,  
        @CallPurpose   = CallPurpose  
    FROM CandidateConnectMaster WITH (NOLOCK)  
    WHERE CombinationID = @CombinationID  
      AND IsActive = 1;  
  
    IF @CandidateGroup = 1  
        EXEC dbo.Beta_usp_CC_JobSeeker  
            @CallPurpose, @CompanyID, @PageNo, @PageSize,  
            @TotalCount OUTPUT, @FilterType, @FromDate, @ToDate;  
  
    ELSE IF @CandidateGroup = 2  
        EXEC dbo.Beta_usp_CC_Onboarding  
            @CallPurpose, @CompanyID, @PageNo, @PageSize,  
            @TotalCount OUTPUT, @FilterType, @FromDate, @ToDate;  
  
    ELSE IF @CandidateGroup = 3  
        EXEC dbo.Beta_usp_CC_ActiveConsultant  
            @CallPurpose, @CompanyID, @PageNo, @PageSize,  
            @TotalCount OUTPUT, @FilterType, @FromDate, @ToDate;  
END;

GO

