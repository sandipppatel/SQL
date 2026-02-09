 CREATE PROCEDURE [dbo].[Usp_SC_SupportProvider_GetUserDetails]         
-- =============================================                                
-- Author  : Ravisha Joshi                              
-- Create date : 14-Oct-2024                                
-- Description : Get all organization details by SupportProviderID                               
-- EXEC command : EXEC Usp_SC_SupportProvider_GetUserDetails 7    
/*----------------------------------------------------------------------------------------------------     
Update History :-      
----------------------------------------------------------------------------------------------------      
SrNo.      UpdatedDate              UpdatedBy                  Description      
2.         15-Oct-2025              Vishakha thorave           To get User States     
----------------------------------------------------------------------------------------------------   
*/    
-- =============================================                     
@SupportProviderUserTxnID INT = 0                
AS                                
BEGIN                                        
 BEGIN TRY                                     
  SET NOCOUNT ON;                  
                
  SELECT  spct.SupportProviderUserTxnID                  
    ,um.DisplayUserName  AS ContactPersonName                
    ,um.WorkPhone    AS PhoneNumber       
    ,spct.SupportProviderID          
 ,um.UserEmail      
    ,um.CountryID                  
    ,um.CityID      
 ,um.StateID      
 ,um.RoleID      
 ,um.IsActive      
    ,um.JobTitleID      
 ,JM.JobTitleText                  
 ,spm.SupportProviderName AS CompanyName        
 ,spct.UserID,  
 StateIdsString = (    
    SELECT STRING_AGG(CAST(StateId AS VARCHAR), ',')    
    FROM UserStateTxn US    
    WHERE US.UserId = um.UserID),  
   CASE WHEN EXISTS (SELECT TOP 1 1 FROM EmailToCAndidate WITH(NOLOCK) WHERE emailsubject = 'Provider Invite Member' AND EmailTo = um.UserEmail)        
  THEN 1         
  ELSE 0        
 END AS IsSendWelcomeEmail        
 ,EmailSentDate = (select top 1 EmailSentDate from emailtocandidate with(nolock) where emailsubject = 'Provider Invite Member' and Emailto = um.UserEmail order by 1 desc)          
  FROM SupportProviderUserTxn spct WITH (NOLOCK)          
  INNER JOIN SupportProviderMaster spm WITH(NOLOCK) ON spm.SupportProviderID = spct.SupportProviderID          
  INNER JOIN UserMaster um WITH(NOLOCK) ON um.UserID = spct.UserID         
  LEFT JOIN JobTitleMaster JM WITH(NOLOCK) ON JM.JobTitleID = um.JobTitleID      
  WHERE spct.SupportProviderUserTxnID = @SupportProviderUserTxnID                
                  
  SET NOCOUNT OFF;                                
 END TRY                                     
 BEGIN CATCH                                     
 IF @@TRANCOUNT > 0                                     
 BEGIN                                     
 ROLLBACK TRANSACTION;                                     
 END;                                     
 EXEC dbo.Usperrorhandling;                                     
 END CATCH;                                     
END;

GO

