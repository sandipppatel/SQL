   
  
  
CREATE PROCEDURE[usp_SC_IU_CaseManagementClient]  
 -- =============================================  
 -- Author  : Kunal Adhikari   
 -- Create date : 08-05-2024   
 -- Update date :  
 -- Description : Insert/Update Data in CaseManagementClient and Related Master Tables .  
 -- EXEC [usp_SC_IU_CaseManagementClient] @ClientID = 9  
 -- =============================================  
 -- Add the parameters for the stored procedure here    
 @ClientID INT  = 0  ---- 10 SP clientID  
   
AS  
BEGIN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from being returned  
  SET NOCOUNT ON;  
  
  DECLARE @CID INT = 0, @Name NVARCHAR(200) = '',  
    @Code VARCHAR(20) = '',  
    @DatabaseName NVARCHAR(100) = 'TalentArbor',  
    @TableName NVARCHAR(100) = 'UserMaster',  
    @ValueField NVARCHAR(100) = 'UserID',  
    @TextField NVARCHAR(200) = 'DisplayUserName',  
    @CreatedBy    INT = 55 ;  
  
  IF EXISTS(SELECT 1 FROM DBO.ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID)  
  BEGIN  
   SELECT @CID = ClientID, @Name = ClientName  FROM TalentArbor.DBO.ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID   
     
   INSERT INTO [dbo].[CaseManagementClient] (  
    Name,  
    Code,  
    DatabaseName,  
    TableName,  
    ValueField,  
    TextField,  
    ParentClientID  
   )  
   VALUES (  
    @Name,  
    @Code,  
    @DatabaseName,  
    @TableName,  
    @ValueField,  
    @TextField,  
    @CID  
   );  
   --- For Example------ 5 (CMgt ClientID) ------ > 10(SP ClientID)  
  
  
   SET @CID = SCOPE_IDENTITY();   
    
   IF @CID > 0   
   BEGIN  
  
     
    --INSERT INTO [dbo].[CaseManagementMasterList]  
    --([Name],[Value],[SortOrder],[CreatedBy],[CreatedOn],[UpdatedBy],[UpdatedOn],[IsActive],[EntryTypeID],[ClientID],[Code],[IsDefaultSelected],[SubCode],[DisplayName],[CaseManagementTicketCategoryMasterID],[ParentMasterListID])  
    --VALUES ('Entity','Job seeker',1,1340,getdate(),1081,getdate(),1,1,@CID,'001',null,null,null,1,null)  
   
    --INSERT INTO [dbo].[CaseManagementMasterList]  
    --([Name],[Value],[SortOrder],[CreatedBy],[CreatedOn],[UpdatedBy],[UpdatedOn],[IsActive],[EntryTypeID],[ClientID],[Code],[IsDefaultSelected],[SubCode],[DisplayName],[CaseManagementTicketCategoryMasterID],[ParentMasterListID])  
    --VALUES ('Entity','Employer',2,1340,getdate(),1081,getdate(),1,1,@CID,'002',null,null,null,1,null)  
   
    --INSERT INTO [dbo].[CaseManagementMasterList]  
    --([Name],[Value],[SortOrder],[CreatedBy],[CreatedOn],[UpdatedBy],[UpdatedOn],[IsActive],[EntryTypeID],[ClientID],[Code],[IsDefaultSelected],[SubCode],[DisplayName],[CaseManagementTicketCategoryMasterID],[ParentMasterListID])  
    --VALUES ('Entity','Consultant',3,1340,getdate(),1081,getdate(),1,1,@CID,'003',null,null,null,1,null)  
   
    --INSERT INTO [dbo].[CaseManagementMasterList]  
    --([Name],[Value],[SortOrder],[CreatedBy],[CreatedOn],[UpdatedBy],[UpdatedOn],[IsActive],[EntryTypeID],[ClientID],[Code],[IsDefaultSelected],[SubCode],[DisplayName],[CaseManagementTicketCategoryMasterID],[ParentMasterListID])  
    --VALUES ('Entity','Support Provider',4,1340,getdate(),1081,getdate(),1,1,@CID,'004',null,null,null,1,null)  
  
      
       
  
  
    --Select * from [CaseManagementMasterList]  
  
    IF OBJECT_ID('Tempdb..#Mapping_CaseManagementMasterList') IS NOT NULL  
    BEGIN  
     DROP TAble #Mapping_CaseManagementMasterList;  
    END  
  
  
    ------------CaseManagementMasterList--------------------------------------------------------------  
    CREATE TABLE #Mapping_CaseManagementMasterList(NewMasterListID int identity(1,1), OldMasterListID int )  
    DECLARE @Ii int  = (Select Max(MasterListID) + 1 FROM CaseManagementMasterList WITH(NOLOCK))  
    DBCC CHECKIDENT(#Mapping_CaseManagementMasterList, reseed, @Ii)  
  
  
    Insert into #Mapping_CaseManagementMasterList(OldMasterListID)  
    SELECT MasterListID  FROM CaseManagementMasterList WITH(NOLOCK) where Name ='Entity' and Clientid = 2 and MasterListID in (112, 170,171,172)  
  
    --SELECT * from #Mapping_CaseManagementMasterList  
  
    --Select * from [CaseManagementMasterList] where Name ='Entity' and Clientid = 2 and MasterListID in (112, 170,171,172)  
    --------------Insert into casemanagementmasterlist table.  
    SET IDENTITY_INSERT casemanagementmasterlist ON;  
  
    INSERT INTO casemanagementmasterlist  
       (masterlistid,  
        [name],  
        [value],  
        sortorder,  
        createdby,  
        createdon,  
        updatedby,  
        updatedon,  
        isactive,  
        entrytypeid,  
        clientid,  
        code,  
        isdefaultselected,  
        subcode,  
        displayname,  
        casemanagementticketcategorymasterid,  
        parentmasterlistid)  
    SELECT t.newmasterlistid,  
        cm.[name],  
        cm.[value],  
        cm.sortorder,  
        cm.createdby,  
        cm.createdon,  
        cm.updatedby,  
        cm.updatedon,  
        cm.isactive,  
        cm.entrytypeid,  
        @CID,  
        cm.code,  
        cm.isdefaultselected,  
        cm.subcode,  
        cm.displayname,  
        cm.casemanagementticketcategorymasterid,  
        cm.parentmasterlistid  
    FROM   casemanagementmasterlist CM WITH(nolock)  
        INNER JOIN #mapping_casemanagementmasterlist T WITH(nolock)  
          ON T.oldmasterlistid = CM.masterlistid  
    WHERE [Name] ='Entity' and Clientid = 2 and MasterListID in (112, 170,171,172)  
  
    SET IDENTITY_INSERT casemanagementmasterlist OFF;   
  
       
    ------CaseManagementRequestType------------------------------  
     IF Object_id('Tempdb..#Mapping_CaseManagementRequestType') IS NOT NULL  
       BEGIN  
        DROP TABLE #mapping_casemanagementrequesttype;  
       END  
  
     CREATE TABLE #mapping_casemanagementrequesttype  
       (  
       newrequesttypeid INT IDENTITY(1, 1),  
       oldrequesttypeid INT  
       )  
  
     DECLARE @I INT = (SELECT Max(requesttypeid) + 1  
        FROM   casemanagementrequesttype WITH(nolock))  
  
     DBCC checkident(#mapping_casemanagementrequesttype, reseed, @I)  
  
     INSERT INTO #mapping_casemanagementrequesttype  
        (oldrequesttypeid)  
     SELECT requesttypeid  
     FROM   casemanagementrequesttype CRT WITH(nolock)   
     INNER JOIN #mapping_casemanagementmasterlist T WITH(nolock) ON T.OldMasterListID = CRT.EntityID   
        
  
     SET IDENTITY_INSERT casemanagementrequesttype ON;  
  
     INSERT INTO casemanagementrequesttype  
        (requesttypeid,  
         entityid,  
         [NAME],  
         isactive,  
         createdby,  
         createdon,  
         accessbyroles,  
         updatedby,  
         updatedon,  
         assignedto,  
         clientid)  
     SELECT map.newrequesttypeid,  
         T.NewMasterListID as EntityID,  
         [NAME],  
         isactive,  
         createdby,  
         createdon,  
         accessbyroles,  
         updatedby,  
         updatedon,  
         assignedto,  
         @CID  
     FROM   casemanagementrequesttype CRT WITH(nolock)  
         INNER JOIN #mapping_casemanagementrequesttype map WITH(nolock)  
           ON map.oldrequesttypeid = crt.requesttypeid  
         INNER JOIN #mapping_casemanagementmasterlist T WITH(nolock) ON T.OldMasterListID = CRT.EntityID   
        
  
     SET IDENTITY_INSERT casemanagementrequesttype OFF;   
  
  
   -------------------------------------------------------------------------------------------  
  
   IF OBJECT_ID('Tempdb..#Mapping_CaseManagementRequestTypeTitle') IS NOT NULL  
   BEGIN  
    DROP TAble #Mapping_CaseManagementRequestTypeTitle;  
   END  
   CREATE TABLE #Mapping_CaseManagementRequestTypeTitle(NewRequestTypeTitleID int identity(1,1), OldRequestTypeTitleID int )  
   DECLARE @Ia int  = (Select Max(RequestTypeTitleID) + 1 FROM CaseManagementRequestTypeTitle WITH(NOLOCK))  
   DBCC CHECKIDENT(#Mapping_CaseManagementRequestTypeTitle, reseed, @Ia)  
  
  
   Insert into #Mapping_CaseManagementRequestTypeTitle(OldRequestTypeTitleID)  
   SELECT RequestTypeTitleID  FROM CaseManagementRequestTypeTitle CRT WITH(NOLOCK)  
    INNER JOIN #mapping_casemanagementrequesttype map WITH(nolock)  
           ON map.oldrequesttypeid = crt.requesttypeid  
              
  
   SET IDENTITY_INSERT CaseManagementRequestTypeTitle on;  
   insert into CaseManagementRequestTypeTitle(RequestTypeTitleID  
   ,RequestTypeID  
   ,Name  
   ,CreatedBy  
   ,CreatedOn  
   ,IsActive  
   ,AccessByRoles  
   ,SortOrder  
   ,UpdatedBy  
   ,UpdatedOn)  
   select t.NewRequestTypeTitleID  
   ,crt.NewRequestTypeID  
   ,cm.Name  
   ,cm.CreatedBy  
   ,cm.CreatedOn  
   ,cm.IsActive  
   ,cm.AccessByRoles  
   ,cm.SortOrder  
   ,cm.UpdatedBy  
   ,cm.UpdatedOn FRom CaseManagementRequestTypeTitle cm with(NOLOCK)  
   INNER JOIN #Mapping_CaseManagementRequestTypeTitle t WITH(NOLOCK) on CM.RequestTypeTitleID = t.OldRequestTypeTitleID  
   INNER JOIN #Mapping_CaseManagementRequestType CRT WITH(NOLOCK) on CRT.OldRequestTypeID = cm.RequestTypeID  
      
   SET IDENTITY_INSERT CaseManagementRequestTypeTitle OFF;  
  
  
   -----------[CaseManagementRequestTypeControl]--------------------------------------------------------------------------------  
   IF OBJECT_ID('Tempdb..#Mapping_CaseManagementRequestTypeControl') IS NOT NULL  
   BEGIN  
    DROP TAble #Mapping_CaseManagementRequestTypeControl;  
   END  
   CREATE TABLE #Mapping_CaseManagementRequestTypeControl(NewRequestTypeControlID int identity(1,1), OldRequestTypeControlID int )  
   DECLARE @Ib int  = (Select Max(RequestTypeControlID) + 1 FROM CaseManagementRequestTypeControl WITH(NOLOCK))  
   DBCC CHECKIDENT(#Mapping_CaseManagementRequestTypeControl, reseed, @Ib)  
  
  
   Insert into #Mapping_CaseManagementRequestTypeControl(OldRequestTypeControlID)  
   SELECT CRT.RequestTypeControlID  FROM CaseManagementRequestTypeControl CRT WITH(NOLOCK)    
   INNER JOIN #Mapping_CaseManagementRequestTypeTitle Map WITH(NOLOCK) On Map.OldRequestTypeTitleID = CRT.RequestTypeTitleID  
   
  
   SET IDENTITY_INSERT CaseManagementRequestTypeControl on;  
   insert into CaseManagementRequestTypeControl(  
   RequestTypeControlID  
   ,RequestTypeTitleID  
   ,Label  
   ,Type  
   ,IsRequired  
   ,DefaultValue  
   ,DataKey  
   ,IsActive  
   ,AccessByRoles  
   ,ControlValidationRuleID  
   ,CreatedBy  
   ,CreatedOn  
   ,UpdatedBy  
   ,UpdatedOn  
   ,Tooltip  
   ,MinLength  
   ,MaxLength  
   ,SortOrder)  
  
   select Map1.NewRequestTypeControlID  
   ,Map.NewRequestTypeTitleID  
   ,CRT.Label  
   ,CRT.Type  
   ,CRT.IsRequired  
   ,CRT.DefaultValue  
   ,CRT.DataKey  
   ,CRT.IsActive  
   ,CRT.AccessByRoles  
   ,CRT.ControlValidationRuleID  
   ,CRT.CreatedBy  
   ,CRT.CreatedOn  
   ,CRT.UpdatedBy  
   ,CRT.UpdatedOn  
   ,CRT.Tooltip  
   ,CRT.MinLength  
   ,CRT.MaxLength  
   ,CRT.SortOrder   
   FROM CaseManagementRequestTypeControl CRT WITH(NOLOCK)    
   INNER JOIN #Mapping_CaseManagementRequestTypeControl Map1 WITH(NOLOCK) On Map1.OldRequestTypeControlID = CRT.RequestTypeControlID  
   INNER JOIN #Mapping_CaseManagementRequestTypeTitle Map WITH(NOLOCK) On Map.OldRequestTypeTitleID = CRT.RequestTypeTitleID  
   
  
   SET IDENTITY_INSERT CaseManagementRequestTypeControl OFF;  
   ---------------------------------------------------------------------------------------------------------  
  
   Insert into [CaseManagementRequestTypeControlScreen] (RequestTypeID  
   ,RequestTypeControlID  
   ,RoleID  
   ,ScreenName  
   ,RenderType  
   ,CreatedBy  
   ,CreatedOn  
   ,UpdatedBy  
   ,UpdatedOn)  
   Select mapT.NewRequestTypeID  
   ,MapC.NewRequestTypeControlID  
   ,cs.RoleID  
   ,cs.ScreenName  
   ,cs.RenderType  
   ,cs.CreatedBy  
   ,cs.CreatedOn  
   ,cs.UpdatedBy  
   ,cs.UpdatedOn  
   FROM [CaseManagementRequestTypeControlScreen] CS WITH(NOLOCK)  
    INNER JOIN [CaseManagementRequestTypeControl] RTC WITH(NOLOCK) ON CS.RequestTypeControlID = RTC.RequestTypeControlID  
    INNER JOIN CaseManagementRequestTypeTitle RTT WITH(NOLOCK) ON RTT.RequestTypeTitleID = RTC.RequestTypeTitleID  
    INNER JOIN CaseManagementRequestType RT WITH(NOLOCK) ON RT.RequestTypeID = RTT.RequestTypeID  
    INNER JOIN #Mapping_CaseManagementRequestType  MapT WITH(NOLOCK) ON MapT.OldRequestTypeID = RT.RequestTypeID  
    INNER JOIN #Mapping_CaseManagementRequestTypeControl  MapC WITH(NOLOCK) ON MapC.OldRequestTypeControlID = RTC.RequestTypeControlID  
       
  
  
   -----------------------------END Script-------------------------------------  
  
      
   Select 'New client is created successfully' as msg  
    
   END  
  END  
  
  
END TRY  
  
 BEGIN CATCH  
  -- Error handling  
  EXEC dbo.uspErrorHandling;  
  Select 'Error getting' Msg  
 END CATCH;  
END;

GO

