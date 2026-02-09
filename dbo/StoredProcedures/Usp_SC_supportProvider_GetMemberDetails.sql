
CREATE PROCEDURE[Usp_SC_supportProvider_GetMemberDetails]          
-- =============================================          
-- Author  : Shilpa Kulkarni        
-- Create date :15-May-2024        
-- Description : Get All Record for Support Provider          
--Parameters : Exec [Usp_SC_supportProvider_GetMemberDetails] 104547,4566         
-- =============================================          
@UserID INT = 0,          
@SupportProviderID INT = 0          
AS          
BEGIN          
 BEGIN TRY          
 SET NOCOUNT ON;        
      Declare @CompanyUserTypeID  INT = 3 ; --for support provider      
  SELECT          
   U.DisplayUserName,          
   U.UserEmail,          
   U.UserID,      
   U.WorkPhone PhoneNumber,      
   R.RoleID,          
   R.RoleName,          
   JT.JobTitleID,          
   JT.JobTitleText,        
   U.IsActive,      
   spm.SupportProviderName  ,  
   spm.SupportProviderID as SupportProviderID  ,
   U.CountryID,
   ZIPCodeID,
   ZIPCode
  FROM UserMaster U WITH (NOLOCK)           
  inner join RoleMaster R WITH (NOLOCK)           
   on U.RoleID = R.RoleID          
  left join JobTitleMaster JT WITH (NOLOCK)           
   on U.JobTitleID = JT.JobTitleID    
  left join SupportProviderMaster spm WITH (NOLOCK)             
   on U.SupportProviderID = spm.SupportProviderID     
   left join ZIPCodeMaster zm with(nolock)
	on zm.CityID = U.CityID
  WHERE  U.UserID = @UserID and spm.SupportProviderID = @SupportProviderID           
   and R.CompanyUserTypeID = @CompanyUserTypeID          
 END TRY          
 BEGIN CATCH          
  EXEC dbo.Usperrorhandling;                  
 END CATCH;          
 END;

GO

