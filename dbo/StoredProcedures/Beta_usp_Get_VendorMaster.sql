CREATE PROCEDURE [Beta_usp_Get_VendorMaster]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-09-2017     
 -- Description : Get  Record of dbo.VendorMaster  
 --Parameters : Exec [Usp_Get_VendorMaster] 1,0  
 -- =============================================  
 /*    
 Change History    
 Sr,No       Name     Date     Changes     
 1)    Shailesh Desai        16 Nov 2023        Get CountryId from Table  
 =============================================    
 */   
 @CompanyID TINYINT =0  
 ,@VendorID INT = 0   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
    
  
  
  SELECT VM.VendorID  
   ,VendorName  
   ,OrganizationName  
   ,Email  
   ,IsSubContractor  
   ,IsActive  
   ,VendorTypeID  
   ,VM.CompanyID  
   ,IsBlackListed  
   ,Mobile=stuff(stuff(Mobile, 4, 0, '-'), 8, 0, '-')  
   ,Office=stuff(stuff(Office, 4, 0, '-'), 8, 0, '-')  
   ,Fax=stuff(stuff(Fax, 4, 0, '-'), 8, 0, '-')  
   ,IsSubscribed  
   ,VW.VendorWebsiteText  
   ,VT.VendorTINumber  
   ,VAN.VendorAliasText  
   ,VAD.Address1  
   ,VAD.MainAddress  
   ,VAD.ZIPCode   
   ,ISNULL(VM.CountryID,1) AS CountryID    
   ,VM.LinkedInURL
        FROM VendorMaster VM WITH (NOLOCK)  
   LEFT JOIN VendorAliasName VAN WITH(NOLOCK)  
    ON VAN.VendorID=VM.VendorID  
   LEFT JOIN VendorTIN VT WITH(NOLOCK)  
    ON VT.VendorID=VM.VendorID  
   LEFT JOIN VendorWebsite VW WITH(NOLOCK)  
    ON VW.VendorID=VM.VendorID  
   LEFT JOIN VendorAddressTxn VAT WITH(NOLOCK)  
    ON VAT.VendorID=VM.VendorID  
   LEFT JOIN Beta_vw_AddressDetail VAD WITH(NOLOCK)  
    ON VAD.AddressID=VAT.AddressID      
  WHERE VM.CompanyID=@CompanyID AND VM.VendorID=@VendorID  
  
  --for checkbox list for add or update vendor  
  SELECT ID=CM.ClientID ,Name=CM.ClientName,IsChecked=CASE WHEN VendorAsSubContractorID IS NOT NULL THEN 1 ELSE 0 END   
   FROM ClientMaster CM WITH(NOLOCK) LEFT JOIN  
    VendorAsSubContractor sc WITH (NOLOCK) ON CM.ClientID=sc.ClientID and VendorID=@VendorID  
  WHERE CM.CompanyID=@CompanyID   
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

