      
CREATE PROCEDURE [dbo].[Usp_SC_Comm_Get_UserLogin]            
-- =============================================           
-- Author  :  Aravindhan. R             
-- Create date :             
-- Description :   get GetUserLogin to Login in to the system            
-- Parameters : Exec [Usp_SC_Comm_Get_UserLogin] 'haresh@rangam.com' --'shaileshdesai@exelon.com'            
-- Updated by : Suchit Khunt            
-- =============================================            
-- Updated By  : Aravindhan             
-- updated On  : on 04-May-2022,             
-- Reason      :Added Mapping client (SPClient Column) to map the respective user from SourcePros            
-- =============================================            
-- Updated By : Aravindhan            
-- Update On : 05-May-2022,             
-- Reason  : Added timezone,dateformat,timeformat,language            
-- =============================================            
-- =============================================            
-- Updated By : Aravindhan            
-- Update On : 19-May-2022,             
-- Reason  : Added ClientHiringManager Column from clientUserTxn            
-- =============================================            
-- Updated By : Aravindhan            
-- Update On : 14-June-2022,             
-- Reason  : Included SourcePros User ID by Email            
-- =============================================            
-- Updated By : Haresh Kyada            
-- Update On : 21-June-2022,             
-- Reason  : Included timezone identifier            
-- =============================================            
-- Updated By : Aravindhan            
-- Update On : 21-Jul-2022,             
-- Reason  : Added SP ClientHiringManager Column from clientUserTxn            
-- =============================================            
-- Updated By : Aravindhan            
-- Update On : 03-Oct-2022,             
-- Reason  : User Verification and User Approval Coulmns are added            
-- =============================================            
-- =============================================            
-- Updated By : Haresh Kyada            
-- Update On : 11 NOC 2022,             
-- Reason  : Client Approval and activate Status check             
-- Add the parameters for the stored procedure here IsClientApproveAndActive           
-- =============================================            
-- =============================================            
-- Updated By : Ravisha Joshi          
-- Update On : 18-June-2024             
-- Reason  : get companyid and clientaccounttypeid          
          
-- Add the parameters for the stored procedure here IsClientApproveAndActive           
-- =============================================            
-- =============================================          
-- Updated By : Hrishikesh Nangare        
-- Update On : 17-March-2025             
-- Reason  : Change join condition for CaseManagementClient to get CaseManagementClientID for sourcepros      
-- =============================================            
-- =============================================          
-- EXEC Usp_SC_Comm_Get_UserLogin 'emp-01@yopmail.com'     
@UserEmail VARCHAR(255) = '',                    
@ClientID  INT          = 0            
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
          
   DECLARE @EmpCompanyUserType INT,@SACompanyID INT,@PfizerClientID INT;
   
   SELECT @EmpCompanyUserType = CAST ((select keyvalue from appconfig with(nolock) where keytext = 'CompanyUserType.Employer') AS INT)         
   select @SACompanyID = KeyValue from AppConfig with(nolock) where keytext = 'RCI.Company.SourceAbled';         
   select @PfizerClientID = KeyValue from AppConfig with(nolock) where keytext = 'PfizerClientID';         

   
      
            IF(@UserEmail IS NOT NULL)            
            --AND @Password IS NOT NULL)            
                BEGIN            
     SELECT TOP 1             
      um.UserID,            
      um.DisplayUserName,            
      um.IsActive,            
      um.UserEmail,             
      um.WorkPhone AS PhoneNumber,            
      CM.ClientID,            
      cm.ClientName,            
      UPT.ValueText AS HomePagePref,            
      AD.FullAddress AS FullAddress,            
      AD.ZIPCode,            
      rm.RoleID,            
      rm.RoleName,            
      rm.CompanyUserTypeID,            
      CM.ClientID AS SPClientID,            
      CUTxn.ClientHiringManagerID AS SPClientHiringManagerID,            
      LS.TimeZone,            
      LS.DateFormat,            
      LS.TimeFormat,            
      LS.Language,            
      CUTxn.ClientHiringManagerID,            
      um.UserID AS SourceProsUserId,   
   (SELECT ISNULL((  
    SELECT CMA.IsActive  
    FROM CommunityMemberMaster CMM  
    INNER JOIN CommunityMemberActivation CMA  
        ON CMA.CommunityMemberID = CMM.CommunityMemberID   
    WHERE CMM.Email = @UserEmail  
), 1)) AS IsCommunityMemberActive,  
      TalentChannelIDs =  (SELECT STUFF((SELECT DISTINCT ',' + CAST(TC.TalentChannelID AS VARCHAR(8)) + '#!#' + TC.DatabaseDisplayName             
     FROM ClientTalentChannelTxn CTCT WITH(NOLOCK)          
     INNER JOIN TalentChannel TC WITH(NOLOCK) ON CTCT.TalentChannelID = TC.TalentChannelID            
     WHERE CTCT.IsActive = 1 AND CTCT.ClientID = CM.ClientID             
     FOR XML PATH('')), 1, 1, ''))            
      ,Identifier=ISNULL(TZ.Identifier,'Eastern Standard Time')            
      ,CPT.ValueText AS SourcingMethod            
      ,UAT.StatusID AS UserApprovalStatus            
      ,CAV.IsVerify AS IsUserVerified            
      --,ClientStatusMasterId        
      --,CAaccTxn.EmployerStatusID        
      ,IsClientApproveAndActive=CASE WHEN ISNULL(ClientStatus.ClientStatusMasterId,1)=2 THEN --Approved            
      CASE WHEN  ISNULL(CAaccTxn.EmployerStatusID,0)=1 THEN --Active            
      1            
      ELSE             
      0            
      END            
      ELSE            
      0            
      END,         
      RolesTxn=STUFF((SELECT ',' + convert(varchar(10),Roles.RoleID)            
     FROM ManageUserRoleTxn Roles WITH(NOLOCK)             
     WHERE Roles.UserID=UM.UserID            
     FOR XML PATH('')),1,1,'')            
      ,um.PasswordHashEncoded            
      ,um.Salt            
      ,CaseManagementClientID=CMC.ClientID            
      ,CASE WHEN CM.ClientID = @PfizerClientID THEN @SACompanyID ELSE um.CompanyID END AS CompanyID            
	  --,um.CompanyID AS CompanyID            
      ,catype.ClientAccountTypeID           
     FROM UserMaster um WITH(NOLOCK)             
     INNER JOIN RoleMaster rm WITH(NOLOCK)             
     ON um.RoleID = rm.RoleID            
     LEFT JOIN ManageUserRoleTxn MRT WITH(NOLOCK)            
     ON MRT.UserID=UM.UserID AND MRT.RoleID=UM.RoleID          
     LEFT JOIN ClientUserTxn CUTxn WITH(NOLOCK)             
     ON um.UserID = CUTxn.UserID         
     INNER JOIN ClientMaster CM WITH(NOLOCK)             
     ON CM.ClientID = CUTxn.ClientID           
     --LEFT JOIN CaseManagementClient CMC WITH(NOLOCK)            
     --ON CMC.ParentClientID=CM.ClientID         
     LEFT JOIN (      
      SELECT * FROM (      
       SELECT ROW_NUMBER() OVER (PARTITION BY ParentClientID ORDER BY ClientID DESC) AS RowNum, *      
       FROM CaseManagementClient WITH(NOLOCK)      
      ) AS CMC_Filtered WHERE RowNum = 1      
     ) CMC ON CMC.ParentClientID = CM.ClientID      
     LEFT JOIN (      
 SELECT ClientID,      
        ClientStatusTxnId,      
        ClientStatusMasterId      
 FROM (      
  SELECT       
   ClientID,      
   ClientStatusTxnId,      
   ClientStatusMasterId,      
   ROW_NUMBER() OVER (      
    PARTITION BY ClientID      
    ORDER BY       
     CASE ClientStatusMasterId       
      WHEN 2 THEN 1  -- Approved has higher priority      
      WHEN 1 THEN 2      
      ELSE 3       
     END,      
     CreatedDate DESC      
   ) AS rn      
  FROM ClientStatusTxn WITH(NOLOCK)      
  WHERE ClientStatusMasterId IN (1, 2)      
 ) ranked      
 WHERE rn = 1      
) ClientStatus ON ClientStatus.ClientID = CM.ClientID             
     LEFT JOIN ClientStatusTxn CST WITH(NOLOCK)            
     ON CST.ClientStatusTxnId=ClientStatus.ClientStatusTxnId           
     LEFT JOIN (            
     SELECT  CSTxn.ClientID            
     ,ClientAccountTxnID=MAX(CSTxn.ClientAccountTxnID)            
     FROM ClientAccountTxn CSTxn WITH(NOLOCK)            
     GROUP BY ClientID                
     )ClientAccount ON ClientAccount.ClientID=CM.ClientID            
     LEFT JOIN ClientAccountTxn CAaccTxn WITH(NOLOCK)       
     ON CAaccTxn.ClientAccountTxnID=ClientAccount.ClientAccountTxnID            
     LEFT JOIN UserPreferenceTxn UPT  WITH(NOLOCK)             
     ON um.UserID = UPT.UserID AND UPT.KeyText = 'HomePagePreference'            
     LEFT JOIN clientaddresstxn CA WITH(NOLOCK)            
     ON CA.ClientID =CM.ClientID            
     LEFT JOIN [vw_SC_AddressDetail] AD             
     ON CA.AddressID=AD.AddressID                  
     LEFT JOIN LocalSettings LS WITH(NOLOCK)            
     ON LS.USERID = CUTxn.UserID            
     LEFT JOIN TimeZone TZ WITH(NOLOCK)             
     ON TZ.Id=LS.TimeZone            
     LEFT JOIN ClientPreferenceTxn CPT WITH(NOLOCK)             
     ON CPT.ClientID = CM.ClientID AND CPT.KeyText='SourcingMethod'            
     LEFT JOIN UserApprovalTxn UAT WITH(NOLOCK)             
     ON UAT.UserID = UM.UserID            
     LEFT JOIN CandidateAppVerification CAV WITH(NOLOCK)             
     ON CAV.VerificationEmail = Um.UserEmail            
     LEFT JOIN ClientAtsTxn CAT WITH(NOLOCK)             
     ON  CAT.MappingClientID=CM.ClientID           
     LEFT JOIN UserCompanyTxn uct WITH(NOLOCK) ON uct.UserID = um.UserID          
     LEFT JOIN ClientAccountType catype WITH (NOLOCK) ON catype.ClientAccountTypeID=uct.ClientAccountTypeID            
     WHERE         
      Um.UserEmail=@userEmail AND        
      um.IsActive=1            
                 END;            
         END TRY            
         BEGIN CATCH            
    EXEC dbo.uspErrorHandling;            
         END CATCH;            
     END;

GO

