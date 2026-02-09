   
CREATE PROCEDURE [dbo].[Beta_usp_Get_ClientHiringManagerMaster]    
 -- =============================================    
 -- Author: HARESH KYADA    
 -- Create date : 09/22/2017    
 -- Description : ClientHiringManagerMaster for individual ClientHiringManagerID    
 --Parameters : Exec [Beta_usp_Get_ClientHiringManagerMaster] 1,7502    
  
 -- Update By : Sweta Rana     
 -- Date : 18-10-2019    
 -- Added LinkedInProfile to Select    
  
 -- Update By : Aravindhan   
 -- Date : 25-08-2025   
 -- Included CountryID  

 -- Update By : Aravindhan   
 -- Date : 24-12-2025   
 -- Ambiguous column name 'CountryID" ErrorHandling  
 -- =============================================   
 --DECLARE
 @CompanyID TINYINT=0    
 ,@ClientHiringManagerID INT = 0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  SELECT cm.ClientHiringManagerID    
   ,ClientHiringManagerName    
   ,clm.ClientID    
   ,DepartmentID    
   ,cm.Title    
   ,cm.Email    
   ,Phone=stuff(stuff(Phone, 4, 0, '-'), 8, 0, '-')    
   ,Fax=stuff(stuff(cm.Fax, 4, 0, '-'), 8, 0, '-')    
   ,Extension    
   ,CA.AddressID    
   ,CA.Address1    
   ,CA.ZIPCode        
   ,CA.MainAddress    
   ,CA.FullAddress    
   ,clm.ClientName    
   ,cm.IsActive    
   ,CA.CountryID  
   ,ISNULL(cm.LinkedInProfile,'') as LinkedInProfile    
   ,[Password] AS 'Password'    
   ,CityName    
   ,StateName    
   ,StateShortName    
   ,CountryName=CASE WHEN CA.CountryID=1 THEN 'United States' ELSE CountryName END    
   ,CountryShortName    
  FROM ClientHiringManagerMaster cm WITH (NOLOCK)    
  LEFT OUTER JOIN ClientHiringManagerContactTxn catxn  WITH (NOLOCK)     
   ON catxn.ClientHiringManagerID = cm.ClientHiringManagerID    
  inner JOIN ClientMaster clm  WITH (NOLOCK)     
   ON clm.ClientID = cm.ClientID    
  LEFT OUTER JOIN Beta_vw_AddressDetail CA  WITH (NOLOCK)     
   ON CA.AddressID= catxn.AddressID    
  WHERE cm.CompanyID=@CompanyID AND cm.ClientHiringManagerID = @ClientHiringManagerID    
 
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

