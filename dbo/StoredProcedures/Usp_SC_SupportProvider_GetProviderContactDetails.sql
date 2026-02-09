    
    
                           
 CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetProviderContactDetails]          
-- =============================================                              
-- Author  : Ravisha Joshi                            
-- Create date : 07-Oct-2024                              
-- Description : Get all organization details by SupportProviderID                             
-- EXEC command : EXEC Usp_SC_SupportProvider_GetProviderContactDetails 104562      
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                  Description  
1.         27-Jun-2025            Ravisha                    Add IsActive in select  
----------------------------------------------------------------------------------------------------  
*/    
-- =============================================                   
@SupportProviderContactTxnID INT = 0              
AS                              
BEGIN                                      
 BEGIN TRY                                   
  SET NOCOUNT ON;                
              
  SELECT  spct.SupportProviderContactTxnID                
    ,spct.ContactPersonName                
    ,spct.OfficeNumber  AS PhoneNumber            
    ,spct.Fax  AS FaxNumber          
    ,spct.SupportProviderID                
    ,am.AddressID                
    ,am.Address1          
    ,am.ZIPCode                
    ,am.ZIPCodeID                
    ,am.CountryID                
    ,isnull(am.CityName,'')+','+isnull(am.StateShortName,'') as FullAddress                 
    ,spct.Title  AS JobTitleText          
    ,spct.PositionGroupMasterID                
    ,spct.Email AS UserEmail         
 ,spm.SupportProviderName AS CompanyName      
 ,spct.UserID    
   ,CASE WHEN EXISTS (SELECT TOP 1 1 FROM EmailToCAndidate WITH(NOLOCK) WHERE emailsubject = 'Provider Invite Member' AND EmailTo = spct.Email)      
  THEN 1       
  ELSE 0      
 END AS IsSendWelcomeEmail      
 ,EmailSentDate = (select top 1 EmailSentDate from emailtocandidate with(nolock) where emailsubject = 'Provider Invite Member' and Emailto = spct.Email order by 1 desc)        
 ,um.IsActive    
  FROM SupportProviderContactTxn spct WITH (NOLOCK)        
  INNER JOIN SupportProviderMaster spm WITH(NOLOCK) ON spm.SupportProviderID = spct.SupportProviderID      
  INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = spct.UserID  
  LEFT JOIN dbo.vw_sc_AddressDetail am WITH (NOLOCK)                
     ON am.AddressID=spct.AddressID                
  WHERE spct.SupportProviderContactTxnID = @SupportProviderContactTxnID              
                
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

