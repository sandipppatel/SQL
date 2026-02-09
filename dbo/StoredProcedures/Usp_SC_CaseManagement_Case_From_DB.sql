
  
  
CREATE PROCEDURE [Usp_SC_CaseManagement_Case_From_DB]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 06 SEPT 2023  
-- Description : Insert case request from different portal like client portal,saourceabled career,rangam career  
/*  
  
DECLARE @tblParam as TT_GenericTypeTxn  
  
insert into @tblParam(LabelName,LabelValue)  
select 'First Name','Haresh'  
union all select 'Last Name','Kyada'  
union all select 'Email','haresh@rangam.com'  
union all select 'Phone','9087048843'  
union all select 'Location','Vadodara'  
union all select 'Country','India'  
union all select 'Client Name',''  
union all select 'Job Order',''  
union all select 'Message','this is test from sql'  
union all select 'What is the best way to contact you?','Email'  
  
EXEC Usp_Case_From_DB  67, 'Pfizer', 'SourceAbled','Looking for Jobs',@tblParam  
  
*/  
/*-----------------------------------------------  
Name  Date  Description  
  
*/  
-- =============================================  
@InterestedInId INT  = NULL,  
@Source Varchar(50)=NULL,  
@CaseCompany VARCHAR(50)=NULL,  
@CaseType VARCHAR(100)=NULL,  
@tblParam as TT_GenericTypeTxn READONLY  
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
    
  
 DECLARE @Tbl as table(ID INT,Names VARCHAR(500))  
  
   
 DECLARE @CompanyID int=0,@ClientID INT=0  
 SELECT @CompanyID=CompanyID FROM CaseManagementCompany WITH(NOLOCK) WHERE name=@CaseCompany  
  
 DECLARE @RequestType VARCHAR(100)=NULL  
 --DECLARE @CaseType Varchar(200);  
 DECLARE @CreatedByName VARCHAR(100)=''  
 DECLARE @AutoGenerateUser VARCHAR(10)  
 DECLARE @CreatedBy INT=0  
 DECLARE @ClientPrimaryEmail VARCHAR(255)=NULL  
 DECLARE @ClientPrimaryUserID INT=0;  
 IF(@CaseCompany='SourceAbled')  
  BEGIN  
   SET @AutoGenerateUser='1'  
   SET @CreatedBy=1  
  
   SELECT @CreatedByName=DisplayUserName  
   FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE UserID=@CreatedBy    
  
   SELECT @ClientID=ClientID,@ClientPrimaryEmail=Email   
   FROM SourceAbled.DBO.ClientMaster WITH(NOLOCK) WHERE ClientName=@Source     
  
   SELECT @ClientPrimaryUserID=UserID FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE UserEmail=@ClientPrimaryEmail  
     
  END  
 ELSE IF(@CaseCompany='SourcePros')  
  BEGIN  
   SET @AutoGenerateUser='55'  
   SET @CreatedBy=55  
     
  END  
 SELECT @RequestType=Value  
 FROM CaseManagementmasterlist WITH(NOLOCK) WHERE MasterListID=@InterestedInId  
   
 --IF(@InterestedInId=1)  
 -- BEGIN  
 --  SET @RequestType='Support Provider'  
 --  --SET @CaseType='General Support'    
 -- END  
 --ELSE IF(@InterestedInId=2) --Employer partnership  
 -- BEGIN  
 --  SET @RequestType='Employer'  
 --  --SET @CaseType='General Support'  
 -- END  
 --ELSE IF(@InterestedInId=4) --Candidate partnership  
 -- BEGIN  
 --  SET @RequestType='Job Seeker'  
 --  --SET @CaseType='General Support'  
 -- END  
 --ELSE IF(@InterestedInId=4) --Candidate partnership  
 -- BEGIN  
 --  SET @RequestType='Candidate Request'  
 --  SET @CaseType='General Support'  
 -- END  
 --select @RequestType,@CaseType,@CompanyID  
 --return  
 IF(@RequestType IS NOT NULL AND @CompanyID>0)  
  BEGIN   
     
   DECLARE @StatusID INT=0  
   DECLARE @PriorityID INT=0  
   DECLARE @EntityID INT=0  
   DECLARE @RequestTypeID int=0;  
   DECLARE @RequestTypeTitleID INT=0  
   DECLARE @Roles VARCHAR(MAX)=NULL  
   DECLARE @Users VARCHAR(MAX)=NULL  
  
   DECLARE @AssignTo VARCHAR(MAX)  
   DECLARE @AssignToName VARCHAR(MAX)  
  
   SELECT @StatusID=MasterListID FROM CaseManagementMasterList WITH(NOLOCK)   
    WHERE name='Status'   
     AND Value='Open'   
     AND CompanyID=@CompanyID  
    
   SELECT @PriorityID=MasterListID FROM CaseManagementMasterList WITH(NOLOCK)   
    WHERE name='Priority'   
     AND Value='High'   
     AND CompanyID=@CompanyID  
  
   SELECT @EntityID=MasterListID FROM CaseManagementMasterList WITH(NOLOCK)    
    WHERE name='Entity'   
     AND Value=@RequestType   
     AND CompanyID=@CompanyID  
  
       
    
  
   SELECT @RequestTypeID=RequestTypeID,@Users=AssignedTo FROM CaseManagementRequestType WITH(NOLOCK)   
    WHERE EntityID=@EntityID   
     AND name=@CaseType  
    
   SELECT @RequestTypeTitleID=RequestTypeTitleID FROM CaseManagementRequestTypeTitle WITH(NOLOCK)  
    WHERE RequestTypeID=@RequestTypeID  
      
    IF LEN(@Users)=0  
     BEGIN  
      SET @Users=NULL;  
     END  
    IF(@Users IS NULL)  
     BEGIN  
      SET @Users=@AutoGenerateUser  
     END  
  
    --SET @Users =@Users +',6'  
    INSERT INTO @Tbl  
      (  
     ID  
       ,Names  
      )  
    EXEC GetAssignedToList @CompanyID,@EntityID,@Roles,@Users   
  
    select @AssignTo = STUFF((  
     SELECT CONCAT(',', LTRIM(RTRIM(STR(ID))))  
         
                    FROM @Tbl  
                    FOR XML PATH('')  
                )  
                , 1, 1, '')  
    select @AssignToName = STUFF((  
     SELECT CONCAT(',', Names)  
         
                    FROM @Tbl  
                    FOR XML PATH('')  
                )  
                , 1, 1, '')  
  
      
  
    IF(@RequestTypeID>0)  
     BEGIN  
      DECLARE @DueDate datetime=DateAdd(Day,7,GETDATE())  
      ,@CandidateID int=null,  
      @AccceptedBy int=null,  
      @RejectedBy int=null,  
      @ForwardedBy int=null,  
      @ForwardedReason nvarchar(MAX)=null,  
      @ForwardedTo nvarchar(MAX)=null,  
      @ForwardedCC nvarchar(MAX)=null,  
      @RejectedReason nvarchar(MAX)=null  
        
      DECLARE @ID INT=1  
      INSERT INTO CaseManagementRequest(RequestTypeID  
       ,EntityID  
       ,PriorityID  
       ,StatusID  
       ,CreatedBy  
       ,CreatedOn  
       ,AssignedTo  
       ,AssignedToName  
       ,RequestFrom  
       ,OwnerShipID  
       ,DueDate  
       ,CreatedByName)  
      VALUES(@RequestTypeID   
      ,@EntityID  
      ,@PriorityID  
      ,@StatusID  
      ,@CreatedBy  
      ,GETDATE()  
      ,@AssignTo  
      ,@AssignToName  
      ,@Source  
      ,@CreatedBy  
      ,@DueDate  
      ,@CreatedByName)  
      
     SET @ID = @@IDENTITY  
       
     IF(@ID>0)  
      BEGIN  
         
       IF(@ClientID>0)  
        BEGIN  
         INSERT INTO CaseManagementUserRequestTxn(RequestID,UserID,ClientID)  
         VALUES(@ID,@ClientPrimaryUserID,@ClientID)  
        END  
  
       INSERT INTO [CaseManagementRequestStatusHistory] (RequestID, StatusID, CreatedBy, CreatedOn)   
       VALUES (@ID, @StatusID, @CreatedBy, GETDATE())  
  
         
       INSERT CaseManagementRequestDetail(RequestID,[Key],[Value],CreatedBy,CreatedOn)  
       SELECT @ID,RTC.RequestTypeControlID,TCV.LabelValue,@CreatedBy,GETDATE()  
       FROM CaseManagementRequestTypeControl RTC WITH(NOLOCK)   
       LEFT JOIN @tblParam TCV   
        ON TCV.LabelName=RTC.Label  
       WHERE RequestTypeTitleID=@RequestTypeTitleID    
  
       --INSERT RequestDetail(RequestID,[Key],[Value],CreatedBy,CreatedOn)  
       --SELECT @ID,RTC.RequestTypeControlID,TCV.LabalValue,@CreatedBy,GETDATE()  
       --FROM RequestTypeControl RTC WITH(NOLOCK)   
       --LEFT JOIN @TblControlVal TCV   
       -- ON TCV.Labal=RTC.Label  
       --WHERE RequestTypeTitleID=@RequestTypeTitleID   
  
       INSERT INTO CaseManagementRequestNote(RequestID,Note,CreatedByID,CreatedOn)  
       SELECT @ID,LabelValue,@CreatedBy,GETDATE()  
       FROM @tblParam WHERE LabelName='Message'  
  
  
       EXEC [SC_CaseManagement_SaveRequestNotification] @ID,@CreatedBy,@AssignTo,@CreatedBy,NULL,@DueDate,@CandidateID,@StatusID,'Open',  
       @PriorityID,'High',  
       @AccceptedBy,@RejectedBy,@ForwardedBy,'Created',@ForwardedReason,@ForwardedTo,@ForwardedCC,@RejectedReason,@Source,'Auto'  
  
      END  
    END  
  End  
    END TRY  
    BEGIN CATCH  
        DECLARE @error INT, @emessage VARCHAR(4000);  
  SELECT @error = ERROR_NUMBER(), @emessage = ERROR_MESSAGE();  
  
  INSERT INTO [CaseManagementErrorLog]  
      ([FileName]  
      ,[DateTime]  
      ,[ErrorMessage]  
      ,[UserID]  
      ,[ErrorType]  
      ,[TargetSite]  
      ,[LineNumber]  
      ,[MethodName]  
      ,[ProjectType])  
   VALUES  
      (ERROR_PROCEDURE()  
      ,GETDATE()  
      ,@emessage  
      ,null  
      ,@error  
      ,null  
      ,ERROR_LINE()  
      ,null  
      ,'SQL')  
  
  RAISERROR ('Usp_SC_CaseManagement_Case_From_DB: %d: %s', 16, 1, @error, @emessage);  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

