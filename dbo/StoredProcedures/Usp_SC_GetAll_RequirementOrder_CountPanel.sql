      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_RequirementOrder_CountPanel]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 11-04-2022        
-- Description: Get count panel data for the Job Order        
--   
--EXEC Usp_SC_GetAll_RequirementOrder_CountPanel 254,0       
--EXEC Usp_SC_GetAll_RequirementOrder_CountPanel 254,2        
--EXEC Usp_SC_GetAll_RequirementOrder_CountPanel 254,3      
-- =============================================        
--Update History        
-- Name : Haresh Kyada        
-- Date :05/06/2022        
-- Added Closed Status ID was wrong as per StatusMaster       
-- =============================================       
-- Name : Aravindhan. R        
-- Date : 06-June-2025        
-- Made RequirementStatusTxn as Left join from Inner join match the jobs total count with Usp_SC_GetAll_RequirementOrder     
-- =============================================     
    
@ClientID AS INT = 0,  
@TalentChannelID AS INT = 0   
AS        
BEGIN        
 BEGIN TRY        
   SET NOCOUNT ON;         
          
 -- SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID = @ClientID;    
    DECLARE @CompanyID INT  = 0;      
   -- ADDED THIS CONDITION TO change into CompanyID  

 SELECT @CompanyID = CompanyID FROM LinkedServerMaster WHERE TalentChannelID = @TalentChannelID
    
 
   --IF @TalentChannelID = 2  
   -- SET @CompanyID = 14  
   --ELSE IF @TalentChannelID = 3  
   -- SET @CompanyID = 1;   
        
  SELECT          
   COUNT(DISTINCT RM.RequirementID) AS 'TotalJobs',    
   (  
    SELECT COUNT(DISTINCT RM.RequirementID)  
    FROM RequirementMaster RM WITH (NOLOCK)  
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)  
        ON RST.RequirementID = RM.RequirementID  
    WHERE   
        RM.ClientID = @ClientID  
        AND RST.StatusID = 1  
        AND (  
            (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))   
            OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)  
        )  
) AS 'Open',  
  
(  
    SELECT COUNT(DISTINCT RM.RequirementID)  
    FROM RequirementMaster RM WITH (NOLOCK)  
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)  
        ON RST.RequirementID = RM.RequirementID  
    WHERE   
        RM.ClientID = @ClientID  
        AND RST.StatusID = 3  
        AND (  
            (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))   
            OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)  
        )  
) AS 'Close',  
  
       
         
   0 AS 'Assessment',        
   0 AS 'Prospective',        
   0 AS 'Submission',        
   0 AS 'ReadyToSubmit',        
   0 AS 'Shortlisted',        
   0 AS 'Interview',        
   SUM(CASE ss.ActionID WHEN 6 THEN 1 ELSE 0 END) AS 'OfferReceived',        
   SUM(CASE ss.ActionID WHEN 7 THEN 1 ELSE 0 END) AS 'OfferAccepted',        
   0 AS 'NotSubmitted',        
   0 AS 'Rejected',        
   0 AS 'Withdraw'            
      
  FROM RequirementMaster RM  WITH (NOLOCK)           
   LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID        
   LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID        
   LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID        
  WHERE RM.ClientID = @ClientID  AND (     
     (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))   
     OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID) )  
      
  GROUP BY RM.ClientID;          
            
   SET NOCOUNT OFF;        
 END TRY        
 BEGIN CATCH        
  EXEC uspErrorHandling;        
    END CATCH;        
END

GO

