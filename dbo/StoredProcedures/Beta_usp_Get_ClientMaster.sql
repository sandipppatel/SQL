CREATE PROCEDURE [Beta_usp_Get_ClientMaster]    
 -- =============================================    
 -- Author: HARESH KYADA    
 -- Create date : 24-Jan-16    
 -- Description : ClientMaster for individual ClientID    
 --Parameters : Exec [Usp_Get_ClientMaster] @ClientID=1    
    
 -- Updated By : Sweta Rana    
 --Update Date : 20-12-2019    
 -- Added EntranceFileName to select     
    
 -- Updated By : Sweta Rana    
 --Update Date : 11-3-2020    
 -- Added ClientType to select     
    
 --Updated By Sweta Rana    
 --Date 10-02-2021    
 --Added Industry Level To Select    
    
 --Updated By: Haresh Kyada    
 --Date  : 03/15/2022    
 --Desc  : added onboarding email settings    
    
 --Updated By: Sandip Patel.    
 --Date  : 03-03-2023    
 --Desc  : added default SDM to client holding SDM    
    
 --Updated by Drashti Patel 11/21/2024 CAB: 10901 : IndustryTypeID    
  
   -- Update By : Aravindhan   
 -- Date : 25-08-2025   
 -- Included CountryID    
 -- =============================================    
 @CompanyID TINYINT=NULL,    
 @ClientID INT = 0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  SELECT CM.ClientID    
   ,ClientName    
   ,CM.CompanyID    
   ,CM.Email    
   ,Mobile=stuff(stuff(Mobile, 4, 0, '-'), 8, 0, '-')    
   ,Office=stuff(stuff(Office, 4, 0, '-'), 8, 0, '-')    
   ,Fax=stuff(stuff(Fax, 4, 0, '-'), 8, 0, '-')    
   ,IsDisplayCareerPage    
   ,CM.IsActive    
   ,CM.ClientAccountTypeID    
   ,IsSubmissionConfirmationRequired    
   ,CoolingOffPeriod    
   ,DrugTestCheckUrl    
   ,BackGroundCheckUrl    
   ,Location=CA.Address1    
   ,CA.ZIPCode     
   ,CA.ZIPCodeID    
   ,CA.MainAddress    
   ,CA.CountryID  
   ,web.ClientWebsiteID    
   ,web.ClientWebsiteText    
   ,cra.ClientCRAID    
   ,cra.ClientCRAEmail     
   ,ch.ClientHoldingID    
   ,ch.ResourceCoordinatorID    
   ,ch.AccountManagerID    
   ,ch.TeamLeadID    
   ,ch.BusinessDevelopmentManagerID    
   ,ch.RangamCareID    
   ,ch.SDMID    
   ,cm.ClientPortalID    
   ,cm.MSPMasterID    
   ,cm.Category    
   ,cm.EntranceFileName as EntrancePhotoName    
   ,cm.ClientTypeID as ClientTypeID    
   ,ISNULL(ShortName,'') as ShortName    
   ,CM.IsTwoStepEnableForUser    
   ,CM.IndustryLevel    
   ,CM.IndustryTypeID-- CAB: 10901    
   ,PriorityCategoryID    
   ,CAT.MappingClientID    
   ,OnBoardingEmail=FM.Email    
   ,IsOnBoardingEmailActive=FM.IsActive    
   ,FM.FromEmailID    
   ,cm.ISSalaryVisible    
  FROM ClientMaster cm WITH (NOLOCK)    
  LEFT OUTER JOIN ClientWebsite web WITH (NOLOCK) ON web.ClientID = cm.ClientID    
  LEFT OUTER JOIN ClientAddressTxn catxn  WITH (NOLOCK)     
   ON catxn.ClientID = cm.ClientID     
  LEFT OUTER JOIN Beta_vw_AddressDetail CA  WITH (NOLOCK)     
   ON CA.AddressID= catxn.AddressID    
  LEFT OUTER JOIN ClientCRA cra WITH (NOLOCK)     
   ON cra.ClientID=cm.ClientID    
  LEFT OUTER JOIN ClientHolding ch WITH (NOLOCK)     
   ON ch.ClientID=cm.ClientID    
  LEFT JOIN ClientAtsTxn CAT WITH(NOLOCK)    
   ON CAT.ClientID=CM.ClientID    
  LEFT JOIN ClientFromEmailTxn CFT WITH(NOLOCK)    
   ON CFT.ClientID=CM.ClientID    
  LEFT JOIN FromEmailMaster FM WITH(NOLOCK)    
   ON FM.FromEmailID=CFT.FromEmailID    
  /*LEFT JOIN IndustryTypeMaster ITM WITH (NOLOCK)    
   ON ITM.IndustryTypeID=CM.IndustryTypeID*/    
  WHERE cm.ClientID=@ClientID and cm.CompanyID=@CompanyID     
    
      
  ;With AA as (    
   Select ClientHoldingTxnID    
        ,cht.ClientID    
        ,cht.UserID    
        ,cht.RoleID    
        ,cht.IsPrimary    
        ,UMM.DisplayUserName AS UserName    
      from ClientHoldingTxn cht WITH (NOLOCK)     
      INNER JOIN UserMaster UMM WITH (NOLOCK) ON UMM.UserID = cht.UserID    
      WHERE cht.ClientID = @ClientID     
      AND cht.IsActive = 1    
      AND cht.CompanyID = @CompanyID     
    )    
       
   SELECT ClientHoldingTxnID,ClientID,UserID, RoleID, IsPrimary, UserName    
   FROM AA    
   UNION       
   Select 0 ClientHoldingTxnID    
        ,@ClientID as ClientID    
        ,UMM.UserID    
        ,11 as RoleID    
,0 as IsPrimary    
        ,UMM.DisplayUserName AS UserName    
      from  UserMaster UMM WITH (NOLOCK)      
     WHERE Userid in (1479,1486,444,122,1314,1054,234,376,432,1701)    
      AND UMM.IsActive = 1    
      AND UMM.CompanyID = @CompanyID    
      And  UMM.DisplayUserName not in (Select UserName FROM AA WHERE RoleID = 11 )    
      ORDER BY UserName ASC    
    
    
    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

