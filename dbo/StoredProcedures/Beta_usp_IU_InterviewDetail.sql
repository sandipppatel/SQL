    
CREATE PROCEDURE [dbo].[Beta_usp_IU_InterviewDetail]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 12/11/2018    
-- Description : insert or update Record of dbo.interview details log    
    
--Updated By Sweta Rana (21-10-2019)    
-- Added New Fields To insert in InterviewDetail    
-- ,@GoogleMapsURL VARCHAR(1000)  = NULL    
-- ,@EntrancePhotoFile VARBINARY(MAX)=NULL    
-- ,@EntrancePhotoName VARCHAR(300)=NULL    
-- ,@EntrancePhotoType VARCHAR(255)=NULL    
    
    
--Updated On : 15-11-2019    
-- Added new Parameter @PointOfContractUserID TO Insert in InterviewDetail    
    
--Update BY : Shailesh Desai On 05 May 2023    
--Added Interview Details to Interview Workspace    
  
--Change History                   
--SR.No     Name             Date                 Changes            Reason                  
--1   Shailesh Desai   28-July-2025         parameter size changes for InterviewThankyouNotes  Same value as per Interview workspace.  
-- =============================================    
 @InterviewDetailID INT = 0    
,@InterviewID INT = 0    
,@ClientHiringManagerID INT = NULL    
,@InterviewAppeal INT = 0    
,@InterviewType INT = 0    
,@InterviewDateTime DATETIME = NULL    
,@InterviewResultID INT = 0    
,@DressCode VARCHAR(100) = NULL    
,@InterviewComment VARCHAR(8000) = NULL    
,@Notes VARCHAR(MAX) = NULL    
,@CandidateFeedbackDescription VARCHAR(MAX) = NULL    
,@ClientFeedbackDescription VARCHAR(MAX) = NULL    
,@PhoneNumber VARCHAR(15) = NULL     
,@PhoneTypeID INT = 0    
,@AddressID INT = 0     
,@RefDocumentFile VARBINARY(MAX)     
,@RefDocumentName VARCHAR(300)     
,@RefDocumentType VARCHAR(255)    
,@UserID INT = 0    
,@VideoLinks VARCHAR(500)    
,@IsCandidateCalling BIT=NULL    
,@ManagerPhone VARCHAR(100)=NULL    
,@CompanyID TINYINT=0    
,@GoogleMapsURL VARCHAR(1000)  = NULL    
,@EntrancePhotoFile VARBINARY(MAX)=NULL    
,@EntrancePhotoName VARCHAR(300)=NULL    
,@EntrancePhotoType VARCHAR(255)=NULL    
,@PointOfContractUserID INT = NULL    
,@ClientFollowup VARCHAR(8000)  = NULL    
,@CandidateThankYouNote VARCHAR(MAX)  = NULL    
,@SelectionID INT=0    
AS     
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON;    
  DECLARE @ID INT = 0     
     
  IF @ClientHiringManagerID=0    
   BEGIN    
    SET @ClientHiringManagerID=NULL    
   END    
  IF @PhoneTypeID=0    
   BEGIN    
    SET @PhoneTypeID=NULL    
   END    
  IF @AddressID=0    
   BEGIN    
    SET @AddressID=NULL    
   END    
    
  IF(NOT EXISTS (SELECT 1 FROM dbo.InterviewDetail WITH (NOLOCK)    
         WHERE InterviewDetailID  = @InterviewDetailID AND CompanyID=@CompanyID))     
   BEGIN    
    IF (@InterviewDateTime IS NOT NULL)    
     BEGIN    
      INSERT INTO [dbo].InterviewDetail    
      (InterviewID,    
      ClientHiringManagerID,    
      InterviewAppeal,    
      InterviewType,    
      InterviewDateTime,    
      DressCode,    
      Notes,    
      ClientFeedbackDescription,    
      CandidateFeedbackDescription,    
      InterviewResultID,    
      RefDocumentFile,    
      RefDocumentName,    
      RefDocumentType,    
      PhoneNumber,    
      PhoneTypeID,     
      AddressID,    
      UserID,    
      InterviewComment,    
      VideoLinks,    
      IsCandidateCalling,    
      ManagerPhone,    
      CompanyID,    
      GoogleMapsUrl,    
      EnteranceFile,    
      EnteranceFileName,    
      EnteranceFileType,    
      PointOfContactUserID,    
      ClientFollowup,    
      CandidateThankYouNote    
      )    
      VALUES    
      (@InterviewID,    
      @ClientHiringManagerID,    
      @InterviewAppeal,    
      @InterviewType,    
      @InterviewDateTime,    
      @DressCode,    
      @Notes,    
      @ClientFeedbackDescription,    
      @CandidateFeedbackDescription,    
      @InterviewResultID,    
      @RefDocumentFile,    
      @RefDocumentName,    
      @RefDocumentType,    
      @PhoneNumber,    
      @PhoneTypeID,    
      @AddressID,    
      @UserID,    
      @InterviewComment,    
      @VideoLinks,    
      @IsCandidateCalling,    
      @ManagerPhone,    
      @CompanyID,    
      @GoogleMapsURL,    
      @EntrancePhotoFile,    
      @EntrancePhotoName,    
      @EntrancePhotoType,    
      @PointOfContractUserID,    
      @ClientFollowup,    
      @CandidateThankYouNote    
      )    
      -- SET @ID = IDENT_CURRENT('InterviewDetail')    
      END    
    
     END    
    ELSE    
     BEGIN    
      UPDATE InterviewDetail    
       SET [InterviewID] = @InterviewID    
       ,[ClientHiringManagerID] = @ClientHiringManagerID    
       ,[InterviewAppeal] = @InterviewAppeal    
       ,[InterviewType] = @InterviewType    
       ,[InterviewDateTime] = @InterviewDateTime     
       ,[DressCode] = @DressCode     
       ,[Notes] = @Notes    
       ,[ClientFeedbackDescription] = @ClientFeedbackDescription    
       ,[CandidateFeedbackDescription] = @CandidateFeedbackDescription    
       ,[InterviewResultID] = @InterviewResultID    
       ,[RefDocumentFile] = @RefDocumentFile     
       ,[RefDocumentName] = @RefDocumentName     
       ,[RefDocumentType] = @RefDocumentType     
       ,[PhoneNumber] = @PhoneNumber     
       ,[PhoneTypeID] = @PhoneTypeID    
       ,[AddressID] = @AddressID    
       ,[UserID] = @UserID    
       ,[GoogleMapsUrl]=@GoogleMapsURL    
       --,[EnteranceFile]=@EntrancePhotoFile    
       --,[EnteranceFileName]=@EntrancePhotoName    
       --,[EnteranceFileType]=@EntrancePhotoType    
       ,InterviewComment=@InterviewComment    
       ,VideoLinks=@VideoLinks    
       ,IsCandidateCalling=@IsCandidateCalling    
       ,ManagerPhone=@ManagerPhone    
       ,PointOfContactUserID=@PointOfContractUserID    
       ,ClientFollowup=@ClientFollowup    
       ,CandidateThankYouNote=@CandidateThankYouNote    
      WHERE   InterviewDetailID  = @InterviewDetailID AND CompanyID=@CompanyID    
          
      --END    
     END     
     IF ISNULL(DATALENGTH(@EntrancePhotoFile), -1) <> -1    
                         BEGIN    
                             UPDATE InterviewDetail    
                               SET    
                                   EnteranceFile = @EntrancePhotoFile,    
                                   EnteranceFileName = @EntrancePhotoName,    
                                   EnteranceFileType = @EntrancePhotoType    
                             WHERE InterviewDetailID = @InterviewDetailID;    
                         END;    
    
     --Start Added Interview Details to Workspace Tab Shailesh Desai On 05 May 2023    
     IF(NOT EXISTS ( SELECT 1 FROM [dbo].CandidateFollowUp WITH (NOLOCK)    
      WHERE SelectionID = @SelectionID AND CompanyID=@CompanyID))    
      BEGIN          
       IF(@InterviewComment IS NOT NULL OR @InterviewComment <> '')    
        BEGIN    
         EXEC Beta_usp_IU_CandidateFollowUp 0,@SelectionID,1,0,@InterviewComment,@UserID,@CompanyID,0    
        END    
       IF(@Notes IS NOT NULL OR @Notes <> '')    
        BEGIN    
         EXEC Beta_usp_IU_CandidateFollowUp 0,@SelectionID,2,0,@Notes,@UserID,@CompanyID,0    
        END    
       IF(@CandidateFeedbackDescription IS NOT NULL OR @CandidateFeedbackDescription <> '')    
        BEGIN    
         EXEC Beta_usp_IU_CandidateFollowUp 0,@SelectionID,3,0,@CandidateFeedbackDescription,@UserID,@CompanyID,0    
        END    
       IF(@CandidateThankYouNote IS NOT NULL OR @CandidateThankYouNote <> '')    
        BEGIN    
         EXEC Beta_usp_IU_CandidateFollowUp 0,@SelectionID,4,0,@CandidateThankYouNote,@UserID,@CompanyID,0    
        END    
       IF(@ClientFollowup IS NOT NULL OR @ClientFollowup <> '')    
        BEGIN    
         EXEC Beta_usp_IU_CandidateFollowUp 0,@SelectionID,5,0,@ClientFollowup,@UserID,@CompanyID,0    
        END    
      END          
      ELSE    
       BEGIN          
        IF(@InterviewComment IS NOT NULL OR @InterviewComment <> '')    
        BEGIN     
         IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)    
          WHERE SelectionID = @SelectionID AND FollowUpTypeID = 1)    
          BEGIN    
           INSERT INTO CandidateFollowUp(    
              SelectionID    
              ,FollowUpTypeID    
              ,IsFollowUp    
              ,Comment    
              ,CreatedBy    
              ,CreatedDate    
              ,CompanyID)    
             VALUES(@SelectionID    
              ,1    
              ,0    
              ,@InterviewComment    
              ,@UserID    
              ,GETDATE()    
              ,@CompanyID    
              )    
          END    
          ELSE    
          BEGIN    
           UPDATE CandidateFollowUp     
           SET Comment = ISNULL(Comment,'') + ' ' + @InterviewComment    
            ,ModifiedBy=@UserID    
            ,ModifiedDate=GETDATE()    
           WHERE CompanyID=@CompanyID     
             AND FollowUpTypeID = 1     
             AND SelectionID = @SelectionID    
          END    
        END    
        IF(@Notes IS NOT NULL OR @Notes <> '')    
        BEGIN     
         IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)    
          WHERE SelectionID = @SelectionID AND FollowUpTypeID = 2)    
          BEGIN    
           INSERT INTO CandidateFollowUp(    
              SelectionID    
              ,FollowUpTypeID    
              ,IsFollowUp    
              ,Comment    
              ,CreatedBy    
              ,CreatedDate    
              ,CompanyID)    
             VALUES(@SelectionID    
              ,2    
              ,0    
              ,@Notes    
              ,@UserID    
              ,GETDATE()    
              ,@CompanyID    
              )    
          END    
          ELSE    
          BEGIN    
           UPDATE CandidateFollowUp     
            SET Comment = ISNULL(Comment,'') + ' ' + @Notes    
             ,ModifiedBy=@UserID    
             ,ModifiedDate=GETDATE()    
            WHERE CompanyID=@CompanyID     
              AND FollowUpTypeID = 2    
              AND SelectionID = @SelectionID    
          END    
        END    
        IF(@CandidateFeedbackDescription IS NOT NULL OR @CandidateFeedbackDescription <> '')    
        BEGIN     
         IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)    
          WHERE SelectionID = @SelectionID AND FollowUpTypeID = 3)    
          BEGIN    
           INSERT INTO CandidateFollowUp(    
              SelectionID    
              ,FollowUpTypeID    
              ,IsFollowUp    
              ,Comment    
              ,CreatedBy    
              ,CreatedDate    
              ,CompanyID)    
             VALUES(@SelectionID    
              ,3    
              ,0    
              ,@CandidateFeedbackDescription    
              ,@UserID    
              ,GETDATE()    
              ,@CompanyID    
              )    
          END    
          ELSE    
          BEGIN    
           UPDATE CandidateFollowUp     
           SET Comment = ISNULL(Comment,'') + ' ' + @CandidateFeedbackDescription    
            ,ModifiedBy=@UserID    
            ,ModifiedDate=GETDATE()    
           WHERE CompanyID=@CompanyID     
             AND FollowUpTypeID = 3    
             AND SelectionID = @SelectionID    
          END           
             
        END    
        IF(@CandidateThankYouNote IS NOT NULL OR @CandidateThankYouNote <> '')    
        BEGIN     
         IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)    
          WHERE SelectionID = @SelectionID AND FollowUpTypeID = 4)    
          BEGIN    
           INSERT INTO CandidateFollowUp(    
              SelectionID    
              ,FollowUpTypeID    
              ,IsFollowUp    
              ,Comment    
              ,CreatedBy    
              ,CreatedDate    
              ,CompanyID)    
             VALUES(@SelectionID    
              ,4    
              ,0    
              ,@CandidateThankYouNote    
              ,@UserID    
              ,GETDATE()    
              ,@CompanyID    
              )    
          END    
          ELSE    
          BEGIN    
           UPDATE CandidateFollowUp     
           SET Comment = ISNULL(Comment,'') + ' ' + @CandidateThankYouNote    
            ,ModifiedBy=@UserID    
            ,ModifiedDate=GETDATE()    
           WHERE CompanyID=@CompanyID     
             AND FollowUpTypeID = 4    
             AND SelectionID = @SelectionID    
          END    
        END    
        IF(@ClientFollowup IS NOT NULL OR @ClientFollowup <> '')    
        BEGIN            
         IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)    
          WHERE SelectionID = @SelectionID AND FollowUpTypeID = 5)    
          BEGIN    
           INSERT INTO CandidateFollowUp(    
              SelectionID    
              ,FollowUpTypeID    
              ,IsFollowUp    
              ,Comment    
              ,CreatedBy    
              ,CreatedDate    
              ,CompanyID)    
             VALUES(@SelectionID    
              ,5    
              ,0    
              ,@ClientFollowup    
              ,@UserID    
              ,GETDATE()    
              ,@CompanyID    
              )    
          END    
          ELSE    
          BEGIN    
           UPDATE CandidateFollowUp     
           SET Comment = ISNULL(Comment,'') + ' ' + @ClientFollowup    
            ,ModifiedBy=@UserID    
            ,ModifiedDate=GETDATE()    
           WHERE CompanyID=@CompanyID     
             AND FollowUpTypeID = 5    
             AND SelectionID = @SelectionID    
          END             
        END    
       END    
   SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

