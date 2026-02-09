CREATE PROCEDURE [Beta_usp_IU_CustomerComplainRegister]    
-- =============================================    
-- Author  : HARESH KYADA    
-- Create date : 09/13/2017    
-- Description : Insert or update CustomerComplainRegister for individual     
-- Parameters : Exec [usp_IU_CustomerComplainRegister]     
    
--Updated By Sweta Rana     
-- Desc : Added new paramter Department ID (Done At time of KPI for rangam cares)    
-- Date : 4/12/2019    
    
--Updated By Sweta Rana     
-- Desc : Added new paramter ProbabilityType,ImpactType,ValueType,RiskStatusID    
-- Date : 16/12/2019    
    
-- Hrishikesh Nangare    
-- Update :  Added  Linked server script     
-- Date : 16/02/2024    

-- chaitali shinde   
-- Update :  Added and save new parameter @DocumentATTACH Beta_AttachmentType READONLY, @DocumentType int= null     
--Date : 16/12/2024  
-- =============================================    
 @CustomerComplainRegisterID int = 0 ,          
 @ClientID int = 0,          
 @Complain varchar(max) = '',          
 @ComplainDate datetime = GETDATE,          
 @CustomerComplainActionDetailID int = 0 ,          
 @RootCauseAnalysis varchar(max) = '',          
 @CorrectiveAction varchar(max) = '',          
 @DateOfCorrectiveAction Datetime  = null,          
 @PreventativeAction varchar(max)  = '',           
 @DateOfPreventativeAction Datetime  = null,          
 @CustomerComplainStatusID int = 0,          
 @CreatedOrModifiedBy INT = 0,          
 @CompanyID TINYINT=NULL,          
 @DepartmentID INT=NULL,          
 @ProbabilityType INT=NULL,          
 @ImpactType INT=NULL,          
 @ValueType INT=NULL,          
 @RiskStatusID INT=NULL,          
 @ClientGeneralDocumentID INT=NULL,      
 @DocumentATTACH Beta_AttachmentType READONLY,      
 @DocumentType int= null      
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON;          
         
  DECLARE @ID INT = 0          
          
   IF ( NOT EXISTS (          
      SELECT 1          
      FROM CustomerComplainRegister WITH (NOLOCK)          
      WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID          
      )          
     )          
    BEGIN          
     INSERT INTO [dbo].[CustomerComplainRegister]          
      ([ClientID]          
      ,[Complain]          
      ,[ComplainDate]          
      ,[CreatedBy]          
      ,[CreatedDate]          
      ,CompanyID          
      ,[DepartmentID]          
      ,[ProbabilityType]          
      ,[ImpactType]          
      ,[ValueType]          
      ,[RiskStatusID]          
      ,ClientGeneralDocumentID          
      )          
     VALUES          
      (@ClientID          
      ,@Complain          
      ,@ComplainDate          
      ,@CreatedOrModifiedBy          
      ,GETDATE()          
      ,@CompanyID          
      ,@DepartmentID          
      ,@ProbabilityType          
      ,@ImpactType          
      ,@ValueType          
      ,@RiskStatusID          
      ,@ClientGeneralDocumentID          
      )          
          
     SET @ID = IDENT_CURRENT('CustomerComplainRegister')          
          
     IF @ID > 0 AND @ID IS NOT NULL          
      BEGIN          
       INSERT INTO [dbo].[CustomerComplainActionDetail]          
        ([CustomerComplainRegisterID]          
        ,[RootCauseAnalysis]          
        ,[CorrectiveAction]          
        ,[DateOfCorrectiveAction]          
        ,[PreventativeAction]          
        ,[DateOfPreventativeAction]          
        ,[CustomerComplainStatusID]          
        ,[CreatedBy]          
        ,[CreatedDate]          
        ,CompanyID)          
       VALUES          
        (@ID          
        ,@RootCauseAnalysis          
        ,@CorrectiveAction          
        ,@DateOfCorrectiveAction          
        ,@PreventativeAction          
        ,@DateOfPreventativeAction          
        ,1          
        ,@CreatedOrModifiedBy          
        ,GETDATE()          
        ,@CompanyID)          
       SET @CustomerComplainActionDetailID = IDENT_CURRENT('CustomerComplainActionDetail')          
      END           
    END          
   ELSE          
    BEGIN    
  SET @ID = @CustomerComplainRegisterID;    
     UPDATE [dbo].[CustomerComplainRegister]          
   SET           
       ClientID = @ClientID,          
       Complain = @Complain,          
       ComplainDate = @ComplainDate,          
       ModifiedBy = @CreatedOrModifiedBy,          
       ModifiedDate  = GETDATE()          
       ,CompanyID=@CompanyID          
       ,DepartmentID=@DepartmentID          
       ,ProbabilityType=@ProbabilityType          
       ,ImpactType=@ImpactType          
       ,ValueType=@ValueType          
       ,RiskStatusID=@RiskStatusID          
       ,ClientGeneralDocumentID=@ClientGeneralDocumentID          
      WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID           
                    
    IF ( EXISTS (          
      SELECT 1          
      FROM CustomerComplainActionDetail WITH (NOLOCK)          
      WHERE CustomerComplainRegisterID = @ID and CustomerComplainActionDetailID = @CustomerComplainActionDetailID          
      )          
     )          
     BEGIN          
      UPDATE [dbo].[CustomerComplainActionDetail]          
         SET [RootCauseAnalysis] = @RootCauseAnalysis          
         ,[CorrectiveAction] = @CorrectiveAction          
         ,[DateOfCorrectiveAction] = @DateOfCorrectiveAction          
         ,[PreventativeAction] = @PreventativeAction          
         ,[DateOfPreventativeAction] = @DateOfPreventativeAction          
         ,[CustomerComplainStatusID] = @CustomerComplainStatusID          
         ,[ModifiedBy] = @CreatedOrModifiedBy          
         ,[ModifiedDate] = GETDATE()          
         ,CompanyID=@CompanyID          
       WHERE CustomerComplainRegisterID = @ID and CustomerComplainActionDetailID = @CustomerComplainActionDetailID          
      END          
    END        
       
 /* =========================      
           DOCUMENTS (MAX 2)      
           REPLACE ON UPDATE      
        ========================= */      
        IF EXISTS (SELECT 1 FROM @DocumentATTACH)      
        BEGIN      
            -- Remove old documents      
            --DELETE      
            --FROM ClientGeneralDocument      
            --WHERE CustomerComplainRegisterID = @ID;      
      
            -- Insert new documents      
            INSERT INTO ClientGeneralDocument      
            (      
                FileName,      
                FileDocument,      
                FileExtension,      
                FileType,      
                Description,      
                ClientID,      
    CreatedBy,      
    CreatedDate,      
    CompanyID,      
    DocumentType,      
                CustomerComplainRegisterID      
            )      
            SELECT      
                AttachmentName,      
                AttachedDocument,      
                DocumentExtension,      
                DocumentType,      
                Null,      
    @ClientID,      
    @CreatedOrModifiedBy,      
    GetDATE(),      
    @CompanyID ,      
               @DocumentType,      
                @ID      
            FROM @DocumentATTACH;      
        END      
  --COMMIT TRANSACTION;      
  SELECT @ID          
  --======================================================================================          
  -- Move data to HealthWorks Database From SourcePros          
  --======================================================================================          
  --SET @ID = IDENT_CURRENT('CustomerComplainRegister')          
  --IF(@ID>0)          
  -- BEGIN          
  --  DECLARE @IsLinked BIT          
  --   ,@LinkedServerName NVARCHAR(100)            
  --   ,@DatabaseName NVARCHAR(100)          
  --   ,@TalentChannelID INT = 0          
  --   ,@query NVARCHAR(MAX)=''               
           
  --  EXEC dbo.Usp_SC_LinkedServer_Existence            
  --   @TalentChannelID = @TalentChannelID,          
  --   @IsLinked = @IsLinked OUTPUT,            
  --   @LinkedServerName = @LinkedServerName OUTPUT,        
  --   @DatabaseName = @DatabaseName OUTPUT,            
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_CustomerComplainRegister';           
          
  --  IF(ISNULL(@IsLinked,0)=1)          
  --   BEGIN          
  --    DECLARE @LinkID VARCHAR(36) = NULL ,          
  --    @ClientLinkID VARCHAR(36) = NULL ,          
  --    @CustomerComplainActionDetailLinkID VARCHAR(36) = NULL ,          
  --    @CustomerComplainStatusText VARCHAR(20) = NULL ,          
  --    @Department VARCHAR(150) = NULL,          
  --    @Probability VARCHAR(250) = NULL,          
  --    @Impact VARCHAR(250) = NULL,          
  --    @RiskRegisterStatusName VARCHAR(250) = NULL,          
  --    @ClientGeneralDocumentLinkID VARCHAR(36) = NULL          
          
  --    SELECT @LinkID = LinkID FROM CustomerComplainRegister WITH(NOLOCK) WHERE CustomerComplainRegisterID=@ID          
  --    SELECT @CustomerComplainActionDetailLinkID = LinkID FROM CustomerComplainActionDetail WITH(NOLOCK) WHERE CustomerComplainActionDetailID=@CustomerComplainActionDetailID          
  --    SELECT @ClientLinkID = LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID          
  --    SELECT @ClientGeneralDocumentLinkID = LinkID FROM ClientGeneralDocument WITH(NOLOCK) WHERE ClientGeneralDocumentID=@ClientGeneralDocumentID          
  --    SELECT @Department=DepartmentName FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentID=@DepartmentID          
  --    SELECT @Probability=Probability FROM ProbabilityMaster WITH(NOLOCK) WHERE  ProbabilityID=@ProbabilityType          
  --    SELECT @Impact=Impact  FROM ImpactMaster WITH(NOLOCK) WHERE ImpactID=@ImpactType          
  --    SELECT @CustomerComplainStatusText=CustomerComplainStatusText FROM CustomerComplainStatusMaster WITH(NOLOCK) WHERE CustomerComplainStatusID=@CustomerComplainStatusID               
  --    SELECT @RiskRegisterStatusName=RiskRegisterStatusName FROM RiskRegisterStatusMaster WITH(NOLOCK) WHERE RiskRegisterStatusID=@RiskStatusID          
                     
  --    IF(@LinkID IS NULL)          
  --     BEGIN          
  --      SET @LinkID=NEWID()          
  --      UPDATE CustomerComplainRegister SET LinkID = @LinkID  WHERE CustomerComplainRegisterID=@ID          
  --     END          
          
  --    IF(@ClientGeneralDocumentLinkID IS NULL)          
  --     BEGIN          
  --      SET @ClientGeneralDocumentLinkID=NEWID()          
  --      UPDATE ClientGeneralDocument SET LinkID = @ClientGeneralDocumentLinkID  WHERE ClientGeneralDocumentID=@ClientGeneralDocumentID          
  --     END               
               
  --    IF(@CustomerComplainActionDetailLinkID IS NULL)          
  --     BEGIN          
  --      SET @CustomerComplainActionDetailLinkID=NEWID()          
  --      UPDATE CustomerComplainActionDetail SET LinkID = @CustomerComplainActionDetailLinkID  WHERE CustomerComplainActionDetailID=@CustomerComplainActionDetailID          
  --     END          
          
  --    SET @query = '          
  --     EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_CustomerComplainRegister          
  --      @LinkID=@LinkID,          
  --      @ClientLinkID=@ClientLinkID ,          
  --      @CustomerComplainActionDetailLinkID=@CustomerComplainActionDetailLinkID ,          
  --      @Complain=@Complain ,          
  --      @ComplainDate=@ComplainDate ,           
  --      @RootCauseAnalysis=@RootCauseAnalysis ,          
  --      @CorrectiveAction=@CorrectiveAction ,          
  --      @DateOfCorrectiveAction=@DateOfCorrectiveAction ,          
  --      @PreventativeAction=@PreventativeAction ,           
  --      @DateOfPreventativeAction=@DateOfPreventativeAction ,          
  --      @CustomerComplainStatusText=@CustomerComplainStatusText,          
  --      @Department=@Department ,          
  --      @Probability=@Probability ,          
  --      @Impact=@Impact,          
  --      @ValueType=@ValueType,          
  --      @RiskRegisterStatusName=@RiskRegisterStatusName ,          
  --      @ClientGeneralDocumentLinkID=@ClientGeneralDocumentLinkID '          
                  
  --    -- Print the dynamic SQL          
  --    PRINT @query          
          
  --    -- Execute the dynamic SQL          
  --    EXEC sp_executesql @query, N'@LinkID VARCHAR(36),@ClientLinkID VARCHAR(36),@CustomerComplainActionDetailLinkID VARCHAR(36),@Complain varchar(max),          
  --     @ComplainDate datetime,@RootCauseAnalysis varchar(max),@CorrectiveAction varchar(max),@DateOfCorrectiveAction Datetime,@PreventativeAction varchar(max),          
  --     @DateOfPreventativeAction Datetime,@CustomerComplainStatusText VARCHAR(20),@Department VARCHAR(150),@Probability VARCHAR(250),@Impact VARCHAR(250),          
  --     @ValueType INT,@RiskRegisterStatusName VARCHAR(250),@ClientGeneralDocumentLinkID VARCHAR(36)',          
  --      @LinkID,@ClientLinkID ,@CustomerComplainActionDetailLinkID ,@Complain ,@ComplainDate ,@RootCauseAnalysis ,@CorrectiveAction ,@DateOfCorrectiveAction,          
  --      @PreventativeAction ,@DateOfPreventativeAction ,@CustomerComplainStatusText ,@Department ,@Probability ,@Impact ,@ValueType ,@RiskRegisterStatusName,          
  --      @ClientGeneralDocumentLinkID               
                                  
  --   END          
  -- END          
 END TRY          
          
 BEGIN CATCH          
  --ROLLBACK TRANSACTION;      
  EXEC dbo.Usperrorhandling          
 END CATCH;          
END

GO

