



CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_TotalInterviewsCount]         
--===========================================================        
--Author  : Ravisha      
--Updated On : 01 July 2024      
--Description : Get detail of Admin Header...        
--Parameters : Exec [Usp_SC_AdminHeader_TotalInterviewsCount] 1,NULL,NULL,NULL,1,1095,0,NULL,NULL,NULL, 'JPMC-0001'        
--===========================================================        
@LocationID    VARCHAR(500) = '1',        
@StartDate     DATETIME     = NULL, --'01/01/2021',        
@EndDate       DATETIME     = NULL, --'12/31/2021',        
@CompanyID     INT          = 1,        
@ClientID      INT          = 0,        
@RequirementID INT          = 0,        
@DepartmentName  VARCHAR(100)   = NULL,        
@CostCenterNumber VARCHAR(100) = NULL,        
@LocationName   VARCHAR(1000) = NULL,        
@RequirementCode   VARCHAR(100) = NULL     
AS      
     BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;         
            DECLARE @PfizerID INT=0  
    select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1; 

                  
         
             IF @LocationID = 'null'      
                OR @LocationID = '0'      
                OR @LocationID = ''      
                OR @LocationID = '1'      
                 BEGIN      
                     SET @LocationID = NULL;      
                 END;      
             DECLARE @tmpLocation TABLE(LocationID INT);      
             IF(@LocationName IS NOT NULL AND @LocationName <> '')      
                 BEGIN      
                     INSERT INTO @tmpLocation(LocationID)      
                            SELECT DISTINCT CM.CityID      
                            FROM CityMaster CM WITH(NOLOCK)       
       INNER JOIN STATEMASTER SM WITH (NOLOCK) ON SM.StateID = CM.StateID      
       INNER JOIN CountryMaster COM WITH (NOLOCK) ON SM.StateID = COM.CountryID      
       WHERE CONCAT(LTRIM(RTRIM(CM.CityName)),', ',LTRIM(RTRIM(SM.StateShortName)),' ', LTRIM(RTRIM(COM.CountryShortName))) IN (select replace(Data,'!~!',',') from dbo.split(@LocationName, ',') )      
                 END;      
             ELSE      
                 BEGIN      
                   SET @LocationName  =  null;      
                 END;      
                  
             
    DECLARE  @TotalInterviews INT = 0;      
   DECLARE @DeptID INT = 0;      
      
        
     DECLARE @CID INT = -1      
     
     select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID       
      
     SET @ClientID = @CID      
        
    
      
    IF @DepartmentName IS NOT NULL AND @DepartmentName <> ''      
    BEGIN      
     SET @DeptID = (SELECT DepartmentID FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentName = @DepartmentName)      
    END      
      
    IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''      
    BEGIN      
     SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode      
    END      
                 
    --Total Interview Count            
             SELECT @TotalInterviews = COUNT(0)      
             FROM dbo.Selection AS S WITH (NOLOCK)      
                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID      
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID      
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
                  INNER JOIN dbo.InterviewTxn AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IM.InterviewID = IT.InterviewID      
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID      
                  LEFT JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.CityID      
             WHERE SS.ActionID = 5      
                   AND Ms.actionTaken = 5      
                   --AND IM.InterviewResultID IN (3)      
                  AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                               
        and  RM.ClientID = @ClientID      
                   AND (((@RequirementID IS NULL      
                          OR @RequirementID = 0)      
                         AND 1 = 1)      
                        OR ((@RequirementID IS NOT NULL      
                             AND @RequirementID > 0)      
                            AND RM.RequirementID = @RequirementID))      
                   AND RST.StatusID <> 10      
          
        AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))      
        AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND RM.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))      
         AND ((@LocationName IS NOT NULL      
        AND EXISTS(Select 1 from @tmpLocation tt Where tt.LocationID = ReqLocation.CityID      
         )) OR (@LocationName IS NULL AND 1 = 1));      
         
          
    SELECT @TotalInterviews AS TotalInterviews;      
        
                          
     SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

