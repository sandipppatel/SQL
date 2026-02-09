  
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  
CREATE PROCEDURE [Beta_usp_Requirement_List]   
/*  
 Author  : Sweta Rana   
 Created date: 7-12-2018  
 Description : Requirement Sub Client for Open,Open/Slot Over,piplined...  
  Parameters : EXEC  [dbo].[usp_Requirement_List]          
       @RequirementIDs  = "" ,  
       @AccountType =  1  
       @CompanyID   
update: 30-06-2025 -- chaitali shinde -- @CompanyID=14 not checked @ClientAccountTypeID
*/  
(  
  
 @AccountType int=NULL,  
 @CompanyID tinyint=1  
)  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  
   
 BEGIN  
   Select RM.RequirementID, Concat(RM.RequirementCode ,' - ', CM.ClientName) as RequirementCode   
   from RequirementMaster RM with (nolock)  
    inner join ClientMaster CM with (nolock) on cm.clientId=RM.clientID  
        --and CM.ClientAccountTypeID=@AccountType  
	   AND (
        @CompanyID != 1 OR CM.ClientAccountTypeID = @AccountType
        ) 
    where RM.RequirementID in(select RequirementID from RequirementStatusTxn with (nolock) where StatusID in (1,6,10))  
    AND RM.CompanyID=@CompanyID  
  END  
  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

