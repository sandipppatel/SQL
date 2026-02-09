  
CREATE PROCEDURE [Usp_Service_Get_RequirementExist]  
 -- =============================================  
 -- Author: Nikita Shah  
 -- Create date : 8-03-2016  
 -- Description :  get RequirementExist for check remote validation  
 -- Parameters : Exec [Usp_Service_Get_RequirementExist] @Re=1  
 -- =============================================  
 @RequirementID INT=0  
 ,@RequirementCode VARCHAR(150)= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   SELECT  rm.RequirementID  
     ,clm.ClientAccountTypeID  
	 , isnull(rm.CompanyID,1) as CompanyID
     FROM RequirementMaster rm WITH(NOLOCK)   
     inner join ClientMaster clm WITH(NOLOCK) on clm.ClientID=rm.ClientID  
     inner join RequirementUserTxn rut WITH(NOLOCK) on rut.RequirementID=rm.RequirementID  
    WHERE UPPER(LTRIM(RTRIM(RequirementCode)))=UPPER(LTRIM(RTRIM(@RequirementCode)))   
      AND rm.RequirementID<>@RequirementID  
      And rut.IsRCApproved=1  
      And rut.IsTLApproved=1  
     
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling    
 END CATCH;  
END

GO

