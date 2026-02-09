  
CREATE PROCEDURE [Usp_SC_IU_OfferAccepted]    
--================================================    
-- Author  : Haresh Kyada    
-- Created On : 04 AUG 2022    
-- Description : Move to offer accepted    
--================================================      
@OfferAcceptedID INT=0    
,@OfferAcceptedStartDate DATETIME=NULL    
,@OfferAcceptedEndDate DATETIME=NULL    
,@BillRateFromClient NUMERIC(9,2)=0    
,@PayRateToCandidate NUMERIC(9,2)=0    
,@PayRateTypeID INT=0    
,@HiringStatusID INT=0    
,@ContractTypeID INT=0    
,@Comment VARCHAR(2000)=NULL    
,@UserID INT=0    
,@SelectionID INT=0    
,@EmailForNegotiation VARCHAR(255)=NULL    
,@PhoneForNegotiation VARCHAR(15)=NULL    
,@WorkDuration INT=NULL    
,@ClientHiringManagerID INT=NULL    
,@AccountManagerID INT=NULL    
,@CurrencyID INT=NULL    
,@OfferReceivedID INT=0    
,@CompanyID INT=1    
AS    
     BEGIN    
         BEGIN TRY    
   SET NOCOUNT ON;    
    
    --select user ID based on SA user    
   DECLARE @SPUserID INT=@UserID       
   --SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)    
    
    
    
    
   IF(@OfferAcceptedStartDate IS NULL)    
    BEGIN    
     IF (@WorkDuration IS NOT NULL)    
      BEGIN    
       IF (@OfferAcceptedStartDate IS NOT NULL)    
        BEGIN    
         SET @OfferAcceptedEndDate=DATEADD(Month,@WorkDuration,@OfferAcceptedStartDate)    
        END    
      END    
    END    
    
    UPDATE [dbo].OfferReceivedInformation    
                SET    
     OfferReceivedStartDate = @OfferAcceptedStartDate    
     ,OfferReceivedEndDate = @OfferAcceptedEndDate    
     ,BillRateFromClient = @BillRateFromClient    
     ,PayRateToCandidate = @PayRateToCandidate    
     ,PayRateTypeID = @PayRateTypeID    
     ,EmailForNegotiation=@EmailForNegotiation    
     ,PhoneForNegotiation=@PhoneForNegotiation    
     ,WorkDuration=@WorkDuration    
     ,ClientHiringManagerID=@ClientHiringManagerID    
     ,AccountManagerID=@AccountManagerID    
     ,CurrencyID=@CurrencyID    
    WHERE OfferReceivedID = @OfferReceivedID;    
    
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
             DECLARE @OfferAcceptedTXNID INT= 0;    
             DECLARE @CandidateID INT= 0;    
             DECLARE @EmploymentMasterID INT= 0;    
             DECLARE @IsEmployee BIT= 0;    
             DECLARE @EmploymentOATXNID INT= 0;    
             DECLARE @ClientID INT= 0;    
      
             ---------- Remove SET Statement when Approval by nikita. Commented on 28/06/2016     
                            
       
            DECLARE @ID INT;    
            DECLARE @MultipleSelectionID INT= 0;    
    
            --BEGIN TRAN;    
            EXEC [dbo].[Usp_SC_IU_MultipleSelection]    
                 0,    
                 7, -- Offer Accepted Action Id    
                 @SPUserID,    
                 @SelectionID,    
				 @CompanyID,
                 @MultipleSelectionID OUTPUT;    
    
   IF NOT EXISTS(SELECT 1 FROM OfferAcceptedTXN WITH (NOLOCK) WHERE MultipleSelectionID = @MultipleSelectionID)    
    BEGIN    
     IF NOT EXISTS(SELECT 1 FROM dbo.OfferAcceptedMaster WITH (NOLOCK) WHERE OfferAcceptedID = @OfferAcceptedID)    
      BEGIN    
       IF(@OfferAcceptedStartDate IS NOT NULL)    
        BEGIN    
         INSERT INTO [dbo].OfferAcceptedMaster    
          (OfferAcceptedStartDate,    
          OfferAcceptedEndDate,    
          BillRateFromClient,    
          PayRateToCandidate,    
          PayRateTypeID,    
          HiringStatusID,    
          ContractTypeID,    
          Comment,    
          CreatedBy,    
          CreatedDate,    
          ModifiedBy,    
          ModifiedDate,    
          ShiftTimingFrom,    
          ShiftTimingTo,    
          CompanyID    
          )    
                                     VALUES    
           (@OfferAcceptedStartDate,    
            @OfferAcceptedEndDate,    
            @BillRateFromClient,    
            @PayRateToCandidate,    
            @PayRateTypeID,    
            @HiringStatusID,    
            @ContractTypeID,    
            @Comment,    
            @SPUserID,    
            GETDATE(),    
            @SPUserID,    
            GETDATE(),    
            NULL,    
            NULL,    
            @CompanyID    
           );    
                                     SET @ID = IDENT_CURRENT('OfferAcceptedMaster');    
                                         
          IF(@ID <> 0)    
          BEGIN    
                                            INSERT INTO [dbo].OfferAcceptedTXN    
            (    
             MultipleSelectionID,    
             OfferAcceptedID,    
             CompanyID    
            )    
                                            VALUES    
            (    
             @MultipleSelectionID,    
             @ID,    
             @CompanyID    
            );    
           SET @OfferAcceptedTXNID = IDENT_CURRENT('OfferAcceptedTXN');    
                                         END    
                                END    
                        END    
                END    
            ELSE    
    BEGIN    
         
     SELECT @OfferAcceptedID = OfferAcceptedID    
                    FROM OfferAcceptedTXN WITH (NOLOCK)    
                    WHERE MultipleSelectionID = @MultipleSelectionID;    
                        
     UPDATE [dbo].OfferAcceptedMaster    
      SET    
       OfferAcceptedStartDate = @OfferAcceptedStartDate,    
       OfferAcceptedEndDate = @OfferAcceptedEndDate,    
       BillRateFromClient = @BillRateFromClient,    
       PayRateToCandidate = @PayRateToCandidate,    
       PayRateTypeID = @PayRateTypeID,    
       HiringStatusID = @HiringStatusID,    
       ContractTypeID = @ContractTypeID,    
       Comment = @Comment,    
       ModifiedBy = @SPUserID,    
       ModifiedDate = GETDATE()                               
      WHERE OfferAcceptedID = @OfferAcceptedID;    
         
      SET @ID = @OfferAcceptedID;    
                 END    
            IF(@ID <> 0)    
                BEGIN    
     IF (@Comment IS NOT NULL)    
      BEGIN    
       INSERT INTO OfferAcceptedCommentTxn(Comments,OfferAcceptedID,CreatedBy,CreatedDate,CompanyID)    
       VALUES(@Comment,@ID,@SPUserID,GETDATE(),@CompanyID)    
      END    
                     --FOR EMPLOYMENTMASTER     
      DECLARE @EmployeeName VARCHAR(500)=NULL    
                     SELECT @OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
      ,@CandidateID =S.CandidateID    
      ,@ClientID=RM.ClientID    
      ,@EmployeeName =CONCAT(REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))), CHAR(160), ''), ', ', REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))), CHAR(160), ''))    
                     FROM OfferAcceptedTXN OAT WITH (NOLOCK)    
      INNER JOIN MultipleSelection MS WITH(NOLOCK)    
       ON MS.MultipleSelectionID=OAT.MultipleSelectionID    
      INNER JOIN Selection S WITH(NOLOCK)    
       ON S.SelectionID=Ms.SelectionID    
      INNER JOIN RequirementMaster RM WITH(NOLOCK)    
       ON RM.RequirementID=S.RequirementID    
      INNER JOIN CandidateMaster CM WITH(NOLOCK)    
       ON CM.CandidateID=S.CandidateID    
      WHERE OAT.OfferAcceptedID = @ID;    
                         
                     SELECT @EmploymentMasterID = EmploymentMasterID FROM EmploymentMaster EM WITH (NOLOCK) WHERE EM.CandidateID = @CandidateID;    
                         
      IF(@HiringStatusID = 2)    
                         BEGIN    
                             SET @IsEmployee = 1;    
                         END;    
                     IF(@EmploymentMasterID = 0)    
                        BEGIN    
                            INSERT INTO [dbo].EmploymentMaster    
                            (    
        CandidateID    
        ,QB_Employee_Id    
        ,EmployeeName    
        ,PayrollConsultantName    
        ,CompanyID    
       )    
                            VALUES    
        (    
        @CandidateID    
        ,NULL    
        ,@EmployeeName    
        ,@EmployeeName    
   ,@CompanyID    
                             );    
                             SET @EmploymentMasterID = IDENT_CURRENT('EmploymentMaster');    
                         END;    
                         
      IF NOT EXISTS( SELECT 1 FROM dbo.EmploymentOfferAcceptedTXN WITH (NOLOCK) WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID)    
      BEGIN    
       INSERT INTO [dbo].EmploymentOfferAcceptedTXN    
        (    
        EmploymentMasterID,    
        OfferAcceptedTXNID,    
        IsEmployee    
        )    
       VALUES    
        (    
        @EmploymentMasterID,    
        @OfferAcceptedTXNID,    
        @IsEmployee    
        );    
                             SET @EmploymentOATXNID = IDENT_CURRENT('EmploymentOfferAcceptedTXN');    
                         END;    
                     ELSE    
                         BEGIN  ------------  Update      
                             UPDATE [dbo].EmploymentOfferAcceptedTXN    
                               SET    
                                   EmploymentMasterID = @EmploymentMasterID,    
                                   OfferAcceptedTXNID = @OfferAcceptedTXNID,    
                                   IsEmployee = @IsEmployee    
                             WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID;    
                                
        SELECT @EmploymentOATXNID = EmploymentOATXNID    
                             FROM [dbo].EmploymentOfferAcceptedTXN    
                             WHERE OfferAcceptedTXNID = @OfferAcceptedTXNID;    
                         END;    
    END    
             EXEC [dbo].[Usp_SC_IU_SingleSelection]    
                  7, -- Offer Accepted Action Id    
                  @SelectionID    
      ,@CompanyID;    
    
             SELECT @EmploymentOATXNID AS EmploymentOATXNID,    
                    @ID AS OfferAcceptedID,    
                    @ClientID AS ClientID;    
            -- COMMIT TRAN;    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
             --ROLLBACK TRAN;    
         END CATCH;    
     END;

GO

