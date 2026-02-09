
CREATE PROCEDURE[Usp_SC_SupportProvider_Get_ContactDetails]             
             
-- =============================================             
-- Author  :Shilpa Kulkarni            
-- Create date : 27-MAY-2024             
-- Description : Get all organization details by user ID             
-- EXEC command : EXEC Usp_SC_SupportProvider_Get_ContactDetails 104568         
       
--select top 5 * from usermaster order by 1 desc       
             
-- =============================================             
@UserID INT           
             
AS             
BEGIN             
 SET NOCOUNT ON;             
 DECLARE @SupportProviderID INT = 0,@DisplayUserName Varchar(50)=null;;             
          
 SELECT @SupportProviderID = SupportProviderID FROM Usermaster WITH(NOLOCK) WHERE UserID = @UserID;           
 SELECT @DisplayUserName = DisplayUserName from Usermaster WITH(NOLOCK) where UserID = @UserID         
   DECLARE @tblDisplayName AS TABLE         
             (ID       INT IDENTITY(1, 1),         
              Name Varchar(50)         
             );         
   INSERT INTO @tblDisplayName(Name)         
                    SELECT [Data]         
                    FROM dbo.split(@DisplayUserName, ' ');        
 IF(@UserID IS NOT NULL)             
 BEGIN             
  WITH UserData AS (           
  SELECT             
   UM.UserID AS UserID,       
   (Select Top 1 Name from @tblDisplayName where ID = 1)  AS FirstName,         
   (Select Top 1 Name from @tblDisplayName where ID = 2)  AS LastName,         
   UM.UserEmail,         
   spm.SupportProviderName,                
   AM.Address1 AS StreetAddress,             
   AM.CountryID AS CountryID,             
   ZCM.ZIPCode AS ZIPCode,             
   COUNTRYM.CountryName AS CountryName,             
   --CCT.OfficeNumber AS PhoneNumber,             
   spw.WebsiteText AS Website,       
   JTM.JobTitleText,   
   UAT.StatusID AS StatusID      
  FROM [dbo].[UserMaster] UM WITH (NOLOCK)             
   INNER JOIN SupportProviderMaster spm WITH(NOLOCK) ON spm.SupportProviderID = UM.SupportProviderID            
   INNER JOIN SupportProviderAddressTxn spADD ON spm.SupportProviderID = spADD.SupportProviderID   
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  ON UM.JobTitleID = JTM.JobTitleID       
   INNER JOIN UserApprovalTxn UAT WITH(NOLOCK) ON UAT.UserID = UM.UserID
   INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = spADD.AddressID             
   INNER JOIN ZipCodeMaster ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID             
  -- INNER JOIN SupportProviderContactTxn CCT WITH(NOLOCK) ON CCT.SupportProviderID = UM.SupportProviderID             
   INNER JOIN  SupportProviderWebsite spW WITH(NOLOCK) ON spW.SupportProviderID = UM.SupportProviderID             
   INNER JOIN CountryMaster COUNTRYM WITH (NOLOCK) ON AM.CountryID = COUNTRYM.CountryID    
    
  WHERE UM.UserID = @UserID              
  ),           
  PointOfContactData AS (           
  SELECT            
   UM.UserEmail AS Email,            
   UM.DisplayUserName AS PointOfContact           
  FROM UserMaster UM WITH(NOLOCK)           
   INNER JOIN SupportProviderMaster spm WITH(NOLOCK) ON UM.UserID = spm.RCIUserID           
  WHERE spm.SupportProviderID = @SupportProviderID           
  )           
  SELECT          
    (Select Top 1 Name from @tblDisplayName where ID = 1)  AS FirstName,         
   (Select Top 1 Name from @tblDisplayName where ID = 2)  AS LastName,         
   UD.UserEmail AS Email,         
   UD.JobTitleText,       
   UD.UserID,           
   UD.SupportProviderName AS OrganizationName,             
   UD.StreetAddress AS OrganizationAddress,           
   UD.CountryID,           
   UD.ZIPCode AS PostalCode,           
   UD.CountryName,           
  -- UD.PhoneNumber,           
   UD.Website,   
   UD.StatusID   
  FROM UserData UD WITH(NOLOCK)           
  --CROSS JOIN PointOfContactData PCD;        
       
     SELECT SupportProviderBusinessTypeTxnID  SupportProvider     ,BusinessTypeID            
    FROM SupportProviderBusinessTypeTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID           
           
        
           
 END             
            
          
SET NOCOUNT OFF;             
END

GO

