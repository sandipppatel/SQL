  
CREATE PROCEDURE[Usp_SC_IU_CandidateEffectiveBillRate]  
 -- =============================================  
 -- Author  : Shailesh Desai
 -- Create date : 12-FEB-2025
 -- Description : Insert or update CandidateEffectiveBillRate and InvoiceDetail   
 -- Parameters : Exec [Usp_SC_IU_CandidateEffectiveBillRate]  
 -- =============================================  
 @CandidateEffectiveBillRateID INT = 0,  
 @EmploymentOATXNID INT = 0,  
 @QBTPayRollTypeID INT = 0,  
 @EffectiveBillRate NUMERIC(9,2) = 0,  
 @EffectiveDate DATETIME = NULL,  
 @Notes VARCHAR(2000) = NULL,  
 @CreatedORModifiedBy INT = 0,  
 @ClientID INT  = 0,  
 @IsStatus INT  = 0,  
 @EffectivePayRate NUMERIC(9,2) = 0,  
 @EmployeeId VARCHAR(50) = NULL,  
 @WeeklyPayroll BIT = NULL,  
 @IsSalaried BIT = NULL,  
 @CompanyID INT = NULL  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT = 0,@IID INT = 0, @EmploymentMasterID INT = 0,@OTMultiplier NUMERIC(9,2) = 0,@PROTMultiplier NUMERIC(9,2) = 0;  
    
  SELECT @OTMultiplier = ISNULL(OTMultiplier,1.0),   
     @PROTMultiplier = ISNULL(PayrateOTMultiplier,1.0)   
    From FinanceClientMaster WITH(NOLOCK) WHERE FinanceClientID = @ClientID  
  
  SELECT TOP 1   
    @EmploymentMasterID = M.EmploymentMasterID ----, M.*, RM.RequirementID, RM.ClientID   
    from EmploymentMaster M WITH(NOLOCK)    
       INNER JOIN EmploymentOfferAcceptedTXN EOT WITH(NOLOCK) on EOT.EmploymentMasterID = M.EmploymentMasterID  
    Where @EmploymentOATXNID = EOT.EmploymentOATXNID --and RM.ClientID = @ClientID   
  
   IF  @CandidateEffectiveBillRateID IS NOT NULL AND @CandidateEffectiveBillRateID > 0   
   BEGIN   
    IF ( NOT EXISTS ( SELECT 1 FROM CandidateEffectiveBillRate WITH (NOLOCK)  
      WHERE  CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID  
      ))  
     BEGIN  
      INSERT INTO [dbo].[CandidateEffectiveBillRate]  
       ([EmploymentMasterID]  
       ,[QBTPayRollTypeID]  
       ,[EffectiveBillRate]  
       ,[EffectiveDate]  
       ,[Notes]  
       ,[CreatedBy]  
       ,[CreatedDate]  
       ,EmploymentOATXNID  
       ,ClientID  
       ,EffectivePayRate  
	   ,CompanyID
        )  
      VALUES  
       (@EmploymentMasterID  
       ,@QBTPayRollTypeID  
       ,@EffectiveBillRate  
       ,@EffectiveDate  
       ,@Notes  
       ,@CreatedORModifiedBy  
       ,GETDATE()  
       ,@EmploymentOATXNID  
       ,@ClientID  
       ,@EffectivePayRate
	   ,@CompanyID)  
  
      SET @ID = IDENT_CURRENT('CandidateEffectiveBillRate')  
  
      IF (@ID > 0 AND @QBTPayRollTypeID = 9 AND @IsStatus = 1)  
       BEGIN  
        IF ( NOT EXISTS ( SELECT 1 FROM CandidateEffectiveBillRate WITH (NOLOCK)  
         WHERE  QBTPayRollTypeID = 10 AND EmploymentMasterID =@EmploymentMasterID and EmploymentOATXNID = @EmploymentOATXNID --AND CAST(EffectiveDate AS DATE) = CAST(@EffectiveDate AS DATE)  
         ))  
                                   BEGIN  
        --print 'Insert OT Entry'  
        INSERT INTO [dbo].[CandidateEffectiveBillRate]  
          ([EmploymentMasterID]  
          ,[QBTPayRollTypeID]  
          ,[EffectiveBillRate]  
          ,[EffectiveDate]  
          ,[Notes]  
          ,[CreatedBy]  
          ,[CreatedDate]  
          ,EmploymentOATXNID  
          ,ClientID  
          ,EffectivePayRate 
		  ,CompanyID
           )  
           VALUES  
          (@EmploymentMasterID  
          ,10  
          ,@EffectiveBillRate * @OTMultiplier -- OT RATE  
          ,@EffectiveDate  
          ,@Notes  
          ,@CreatedORModifiedBy  
          ,GETDATE()  
          ,@EmploymentOATXNID  
          ,@ClientID  
          ,@EffectivePayRate * @PROTMultiplier
		  ,@CompanyID)  
  
          SET @IID = IDENT_CURRENT('CandidateEffectiveBillRate')  
         END  
        END  
     END  
    ELSE  
     BEGIN  
      UPDATE [dbo].[CandidateEffectiveBillRate]  
         SET [EffectiveBillRate] = @EffectiveBillRate  
        ,[EffectiveDate] = @EffectiveDate  
        ,[Notes] = @Notes  
        ,[ModifiedBy] = @CreatedORModifiedBy  
        ,[ModifiedDate] = GETDATE()  
        ,[EffectivePayRate] = @EffectivePayRate  
      WHERE  CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID   
        AND [EmploymentMasterID] = @EmploymentMasterID  
        AND [QBTPayRollTypeID] = @QBTPayRollTypeID        
  
      SELECT @ID = @CandidateEffectiveBillRateID  
  
      IF (@ID > 0 AND @QBTPayRollTypeID = 9 AND @IsStatus = 1)  
       BEGIN  
        IF (NOT EXISTS ( SELECT 1 FROM CandidateEffectiveBillRate WITH (NOLOCK)  
         WHERE  QBTPayRollTypeID = 10 AND EmploymentMasterID =@EmploymentMasterID and EmploymentOATXNID = @EmploymentOATXNID --AND CAST(EffectiveDate AS DATE) = CAST(@EffectiveDate AS DATE)  
         ))  
         BEGIN  
          --print 'Insert OT Entry'  
          INSERT INTO [dbo].[CandidateEffectiveBillRate]  
           ([EmploymentMasterID]  
           ,[QBTPayRollTypeID]  
           ,[EffectiveBillRate]  
           ,[EffectiveDate]  
           ,[Notes]  
           ,[CreatedBy]  
           ,[CreatedDate]  
           ,EmploymentOATXNID  
           ,ClientID  
           ,EffectivePayRate  
		   ,CompanyID
            )  
            VALUES  
           (@EmploymentMasterID  
           ,10  
           ,@EffectiveBillRate * @OTMultiplier -- OT RATE  
           ,@EffectiveDate  
           ,@Notes  
           ,@CreatedORModifiedBy  
           ,GETDATE()  
           ,@EmploymentOATXNID  
           ,@ClientID  
           ,@EffectivePayRate * @PROTMultiplier
		   ,@CompanyID)  
  
          SET @IID = IDENT_CURRENT('CandidateEffectiveBillRate')  
         END  
        ELSE   
         BEGIN  
          SELECT top 1 @IID = CandidateEffectiveBillRateID FROM CandidateEffectiveBillRate WITH (NOLOCK)  
           WHERE  QBTPayRollTypeID = 10 AND EmploymentMasterID = @EmploymentMasterID AND EmploymentOATXNID = @EmploymentOATXNID   
           ORDER BY CandidateEffectiveBillRateID DESC  
           --AND CAST(EffectiveDate AS DATE) = CAST(@EffectiveDate AS DATE)  
             
           UPDATE [dbo].[CandidateEffectiveBillRate]  
              SET [EffectiveBillRate] = @EffectiveBillRate * @OTMultiplier  
             ,[EffectiveDate] = @EffectiveDate  
             ,[Notes] = @Notes  
             ,[ModifiedBy] = @CreatedORModifiedBy  
             ,[ModifiedDate] = GETDATE()  
             ,[EffectivePayRate] = @EffectivePayRate * @PROTMultiplier  
           WHERE  CandidateEffectiveBillRateID = @IID  
            AND [EmploymentMasterID] = @EmploymentMasterID  
            AND [QBTPayRollTypeID] = 10  
            AND EmploymentOATXNID = @EmploymentOATXNID  
         END  
       END  
     END  
   END    
  ELSE --For Add Direct New Rate From Finance.  
   BEGIN  
    INSERT INTO [dbo].[CandidateEffectiveBillRate]  
       ([EmploymentMasterID]  
       ,[QBTPayRollTypeID]  
       ,[EffectiveBillRate]  
       ,[EffectiveDate]  
       ,[Notes]  
       ,[CreatedBy]  
       ,[CreatedDate]  
       ,EmploymentOATXNID  
       ,ClientID  
       ,EffectivePayRate 
	   ,CompanyID
       )  
      VALUES  
       (@EmploymentMasterID  
       ,@QBTPayRollTypeID  
       ,@EffectiveBillRate  
       ,@EffectiveDate  
       ,@Notes  
       ,@CreatedORModifiedBy  
       ,GETDATE()  
       ,@EmploymentOATXNID  
       ,@ClientID  
       ,@EffectivePayRate
	   ,@CompanyID)  
  
      SET @ID = IDENT_CURRENT('CandidateEffectiveBillRate')  
   END  
  
   IF @ID > 0   
    BEGIN  
    IF NOT EXISTS(SELECT 1 FROM [CandidateEffectiveBillRateCommentTxn] WITH (NOLOCK) WHERE (NOTES = @Notes AND [EffectiveBillRate] = @EffectiveBillRate AND IsStatus = @IsStatus)   
        AND [CandidateEffectiveBillRateID] = @ID)  
        BEGIN  
        INSERT INTO [dbo].[CandidateEffectiveBillRateCommentTxn]  
           ([CandidateEffectiveBillRateID]  
           ,[EffectiveBillRate]  
           ,[EffectiveDate]  
           ,[Notes]  
           ,[CreatedBy]  
           ,[CreatedDate]  
        ,[IsStatus]  
        ,EffectivePayRate
		,CompanyID)  
         VALUES  
           (@ID  
           ,@EffectiveBillRate  
           ,@EffectiveDate  
           ,@Notes  
           ,@CreatedORModifiedBy  
           ,GETDATE()  
        ,@IsStatus  
        ,@EffectivePayRate
		,@CompanyID)  
        END  
    END  
  
    IF @IID > 0   
    BEGIN  
    IF NOT EXISTS(SELECT 1 FROM [CandidateEffectiveBillRateCommentTxn] WITH (NOLOCK) WHERE (NOTES = @Notes AND [EffectiveBillRate] = @EffectiveBillRate AND IsStatus = @IsStatus)   
        AND [CandidateEffectiveBillRateID] = @IID)  
        BEGIN  
        INSERT INTO [dbo].[CandidateEffectiveBillRateCommentTxn]  
           ([CandidateEffectiveBillRateID]  
           ,[EffectiveBillRate]  
           ,[EffectiveDate]  
           ,[Notes]  
           ,[CreatedBy]  
           ,[CreatedDate]  
        ,[IsStatus]  
        ,EffectivePayRate
		,CompanyID)  
         VALUES  
           (@IID  
           ,@EffectiveBillRate * @OTMultiplier  
           ,@EffectiveDate  
           ,@Notes  
           ,@CreatedORModifiedBy  
           ,GETDATE()  
        ,@IsStatus  
        ,@EffectivePayRate * @PROTMultiplier
		,@CompanyID)  
        END  
    END  
  
    IF(@IsStatus = 1 AND @QBTPayRollTypeID = 9)  
     BEGIN  
     UPDATE Employment   
     SET BillRate = @EffectiveBillRate  
      ,PayRate = @EffectivePayRate  
     WHERE EmploymentOATXNID = @EmploymentOATXNID  
     END  
  
    IF(@EmployeeId IS NOT NULL OR @EmployeeId <> '')  
     BEGIN  
     UPDATE EmploymentMaster  
     SET EmployeeId = @EmployeeId,WeeklyPayroll = @WeeklyPayroll,IsSalaried = @IsSalaried  
     WHERE [EmploymentMasterID] = @EmploymentMasterID  
     END  
  
  SELECT @ID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

