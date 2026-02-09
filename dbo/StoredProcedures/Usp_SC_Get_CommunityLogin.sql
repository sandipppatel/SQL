
CREATE PROCEDURE [Usp_SC_Get_CommunityLogin]
-- =============================================
-- Author		:  Aravindhan. R	
-- Create date	:	12-Dec-2022
-- Description	:   get GetUserLogin to Login in to the system
-- Parameters	:	Exec Usp_SC_Get_CommunityLogin 'aradmin@ravi.com','0iTXQAHSWplxz0Yw4fVfAw=='

-- Revised History:
--  Name : Sunil Patel
--	Date : 17/01/2023
--	DESC : 1)Add missing RoleID

-- Add the parameters for the stored procedure here	IsClientApproveAndActive
@UserEmail VARCHAR(255) = NULL
,@Password  VARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             IF(@UserEmail = '')
                 BEGIN
                     SET @UserEmail = NULL;
                 END;
             --IF(@Password = '')
             --    BEGIN
             --        SET @Password = NULL;
             --    END;
             SET NOCOUNT ON;
             IF(@UserEmail IS NOT NULL)
                -- AND @Password IS NOT NULL)
                 BEGIN
					SELECT TOP 1 						
						cmm.CommunityMemberID,
						cmm.CommunityMemberID AS UserID,
						Cmm.Email AS UserEmail,
						concat(CMP.FirstName, ' ', CMP.LastName) AS DisplayUserName,
						IsUserVerified = Case When  CAV.IsVerify = 1 OR CAVe.IsVerify = 1 THEN 1 ELSE 0 END,					
						CCTxn.CommunityClientID,
						CC.CommunityClientName AS ClientName,
					    CMA.IsActive,
						CRM.CommunityRoleText AS RoleName,	
						CRM.COmmunityRoleID	AS RoleID,						
						Identifier=ISNULL(TZ.Identifier,'Eastern Standard Time'),
						CC.CommunityClientName,
						UM.UserID as ATSUserID
						,CMM.PasswordHashEncoded
						,CMM.Salt
							,RolesTxn = (	  SELECT STUFF((SELECT ','+ LTRIM(RTRIM(CRM.CommunityRoleID))
							FROM CommunityMemberRoleTxn cmrTxn								
							LEFT JOIN CommunityRoleMaster CRM
							on CRM.CommunityRoleID = cmrTxn.CommunityRoleID
							WHERE  cmrTxn.CommunityMemberID = cmm.CommunityMemberID
							FOR XML PATH('')), 1, 1, '') )
				
					FROM CommunityMemberMaster CMM  WITH(NOLOCK) 				
					LEFT JOIN UserCommunityMappingTxn UCM  
						ON UCM.CommunityMemberID = CMM.CommunityMemberID
					LEFT JOIN UserMaster UM WITH(NOLOCK)
						ON UM.UserID=UCM.UserID AND UM.IsActive=1	
					LEFT JOIN CommunityMemberActivation CMA
						ON CMA.CommunityMemberID = CMM.CommunityMemberID
					LEFT JOIN CommunityAppVerification CAV WITH(NOLOCK) 
						ON CAV.CommunityMemberId = CMM.CommunityMemberID	
					LEFT JOIN CandidateAppVerification CAVe WITH(NOLOCK) 
						ON CAVe.VerificationEmail = CMM.Email	
					LEFT JOIN CommunityMemberProfile CMP
						ON CMP.CommunityMemberID = CMM.CommunityMemberID				
					LEFT JOIN CommunityClientMemberTxn CCTxn  WITH(NOLOCK) 
						ON CCTxn.CommunityMemberID = CMM.CommunityMemberID	
					LEFT JOIN CommunityClient CC  WITH(NOLOCK) 
						ON CC.CommunityClientID = CCTxn.CommunityClientID	
					LEFT JOIN CommunityMemberRoleTxn CRMTxn WITH(NOLOCK)
						ON CRMTxn.CommunityMemberID = CMM.CommunityMemberID	
					LEFT JOIN CommunityRoleMaster CRM WITH(NOLOCK)
						ON CRM.CommunityRoleID = CRMTxn.CommunityRoleID
			  		LEFT JOIN   CommunityMemberSettingsTxn Cset with(nolock)
						ON Cset.CommunityMemberID=CMM.CommunityMemberID
					LEFT JOIN TimeZone TZ WITH(NOLOCK) 
						ON TZ.Id=Cset.TimeZoneID		
					WHERE CMM.Email=@userEmail AND CMA.IsActive=1 --and CMM.Password=@password  
                 END;
         END TRY
         BEGIN CATCH
    EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

