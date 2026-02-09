CREATE PROCEDURE [Beta_usp_GetAll_ClientMaster_ForImport]  
 -- =============================================  
 -- Author  : HARESH KYADA  
 -- Create date : 02-06-2020  
 -- Description : Get All Record of Client for import requirement   
 -- =============================================  
 @CompanyID TINYINT=NULL  
 ,@ClientAccountTypeID INT = 0   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
         
  SELECT CM.ClientID  
    ,ClientName  
                ,CM.CompanyID  
               FROM ClientMaster CM WITH(NOLOCK)where ClientID in(2,3,5,6,20,21,22,23,26,29,31,39,54,86,87,105,106  
      ,115,138,146,147,148,149,153,156,159,162,164,166,172,173,178  
      ,184,190,191,196,200,201,203,209,212,216,217,219,224,225,227  
      ,230,234,235,236,239,242,247,248,249,257,262,267,270,255,263)  
     AND cm.CompanyID=@CompanyID  
     --AND CM.ClientAccountTypeID=@ClientAccountTypeID               
     AND IsActive=1  
     Order by ClientName asc  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

