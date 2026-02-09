CREATE PROCEDURE [Usp_SC_IU_Move_To_PendingAction] --==============================================        

/*        
 Author  : Haresh Kyada        
 Created On : 25 JUL 2022        
 Description : Move potential macthes to Pending Action        
 Parameters : EXEC [dbo].[Usp_SC_IU_Move_To_PendingAction]       
     
 Included IntensityDetailSelection for matching jobs get in-synch with sourcepprosATS     
 By Aravindhan On 20-May-2024    
*/
--==============================================        
@SelectionID INT = 0, 
@RequirementID INT = 0, 
@SubmissionID INT = 0, 
@PayRateToCandidate NUMERIC(9, 2) = 0, 
@PayRateTypeID INT = 0, 
@SubmissionStatus INT = 0, 
@Avaliability VARCHAR(100) = NULL, 
@ResumeID INT = NULL, 
@SubmissionComment VARCHAR(MAX) = NULL, 
--submisisonComment        
@SalesPitchComment VARCHAR(MAX) = NULL, 
--sales pitch        
@IsSubmitted BIT = 0, 
@ShiftPreference INT = 0, 
@UserID INT = 0, 
@CompanyID INT = 1, 
@CurrencyID INT = NULL, 
@FileName VARCHAR(300) = NULL, 
@FileExtension VARCHAR(10) = NULL, 
@FileType VARCHAR(255) = NULL, 
@FileContent VARBINARY(MAX) = NULL, 
@IsCRAChecked BIT = 0 AS BEGIN BEGIN TRY ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED        
SET 
  NOCOUNT ON;
DECLARE @ID INT;
DECLARE @MultipleSelectionID INT = 0;
DECLARE @FedralID VARCHAR(15) = NULL, 
@IsReadyForBGCheck BIT = 0, 
@IsReadyForDrugTest BIT = 0, 
@CandidateID INT = 0, 
@PreviousStatus INT = 0, 
@BillRateFromClient NUMERIC(9, 2) = 0, 
@IsRTS BIT = 0 --select user ID based on SA user        
DECLARE @SPUserID INT = @UserID --SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)        
SELECT 
  @BillRateFromClient = BillRateFromClient 
FROM 
  RequirementRate WITH (NOLOCK) 
WHERE 
  RequirementID = @RequirementID IF @BillRateFromClient IS NULL BEGIN 
SET 
  @BillRateFromClient = 0;
END EXEC [dbo].[USP_SC_IU_MultipleSelection] 0, 
3, 
-- move to pending action         
@SPUserID, 
@SelectionID, 
@CompanyID, 
@MultipleSelectionID OUTPUT;
INSERT INTO IntensityDetailSelection (
  SelectionID, IntensityMasterID, UserID, 
  ResumeStatus, IntensityComment, 
  CommentDate, CommentBy, CompanyID
) 
VALUES 
  (
    @SelectionID, 
    9, 
    @UserID, 
    4, 
    'Submitted from SP 1.0', 
    GETDATE(), 
    @UserID, 
    @CompanyID
  ) IF (@SubmissionID = 0) BEGIN 
SELECT 
  @SubmissionID = SubmissionID 
FROM 
  SubmissionTXN WITH (NOLOCK) 
WHERE 
  MultipleSelectionID = @MultipleSelectionID END IF @SubmissionStatus = 2 BEGIN 
SELECT 
  @CandidateID = S.Candidateid, 
  @RequirementID = S.RequirementID, 
  @PreviousStatus = SubmissionStatus 
FROM 
  SubmissionMaster SM WITH (NOLOCK) 
  INNER JOIN SubmissionTxn ST WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID 
  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = ST.MultipleSelectionID 
  AND MS.ActionTaken = 3 
  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
WHERE 
  SM.SubmissionID = @SubmissionID;
IF (@PreviousStatus = 1) BEGIN 
UPDATE 
  MultipleSelection 
SET 
  ActionTakenDate = GETDATE() 
WHERE 
  MultipleSelectionID = @MultipleSelectionID;
END;
END IF NOT EXISTS (
  SELECT 
    1 
  FROM 
    dbo.SubmissionMaster WITH (NOLOCK) 
  WHERE 
    SubmissionID = @SubmissionID
) BEGIN INSERT INTO [dbo].[SubmissionMaster] (
  BillRateFromClient, PayRateToCandidate, 
  PayRateTypeID, SubmissionStatus, 
  [Availability], ResumeID, FederalID, 
  IsReadyForBackgroundCheck, IsReadyForDrugTest, 
  IsRTS, CompanyID, ShiftPreference, 
  CurrencyID, IsCRAChecked
) 
VALUES 
  (
    @BillRateFromClient, @PayRateToCandidate, 
    @PayRateTypeID, @SubmissionStatus, 
    @Avaliability, @ResumeID, @FedralID, 
    @IsReadyForBGCheck, @IsReadyForDrugTest, 
    @IsRTS, @CompanyID, @ShiftPreference, 
    @CurrencyID, @IsCRAChecked
  );
SET 
  @SubmissionID = IDENT_CURRENT('SubmissionMaster');
INSERT INTO [dbo].SubmissionTXN (
  MultipleSelectionID, SubmissionID, 
  CompanyID
) 
VALUES 
  (
    @MultipleSelectionID, @SubmissionID, 
    @CompanyID
  );
END ELSE BEGIN 
UPDATE 
  [dbo].[SubmissionMaster] 
SET 
  BillRateFromClient = @BillRateFromClient, 
  PayRateToCandidate = @PayRateToCandidate, 
  PayRateTypeID = @PayRateTypeID, 
  SubmissionStatus = @SubmissionStatus, 
  [Availability] = @Avaliability, 
  ResumeID = @ResumeID, 
  FederalID = @FedralID, 
  IsReadyForBackgroundCheck = @IsReadyForBGCheck, 
  IsReadyForDrugTest = @IsReadyForDrugTest, 
  ShiftPreference = @ShiftPreference, 
  CurrencyID = @CurrencyID, 
  IsCRAChecked = @IsCRAChecked 
WHERE 
  SubmissionID = @SubmissionID;
END IF @SubmissionID > 0 BEGIN --sales pitch comment        
IF (@SalesPitchComment IS NOT NULL) BEGIN IF NOT EXISTS (
  SELECT 
    1 
  FROM 
    [dbo].SubmissionAccountManagerComment WITH (NOLOCK) 
  WHERE 
    SubmissionID = @SubmissionID
) BEGIN INSERT INTO [dbo].SubmissionAccountManagerComment (
  SubmissionID, AccountManagerComment, 
  CompanyID
) 
VALUES 
  (
    @SubmissionID, @SalesPitchComment, 
    @CompanyID
  );
END ELSE BEGIN 
UPDATE 
  [dbo].SubmissionAccountManagerComment 
SET 
  SubmissionID = @SubmissionID, 
  AccountManagerComment = @SalesPitchComment 
WHERE 
  SubmissionID = @SubmissionID;
END;
END --submisison comment        
IF (@SubmissionComment IS NOT NULL) BEGIN IF NOT EXISTS (
  SELECT 
    1 
  FROM 
    [dbo].SubmissionComment WITH (NOLOCK) 
  WHERE 
    SubmissionID = @SubmissionID
) BEGIN INSERT INTO [dbo].SubmissionComment (
  SubmissionID, SubmissionComment, 
  CompanyID
) 
VALUES 
  (
    @SubmissionID, @SubmissionComment, 
    @CompanyID
  );
END ELSE BEGIN 
UPDATE 
  [dbo].SubmissionComment 
SET 
  SubmissionID = @SubmissionID, 
  SubmissionComment = @SubmissionComment 
WHERE 
  SubmissionID = @SubmissionID;
END END --submisison by user        
IF NOT EXISTS (
  SELECT 
    1 
  FROM 
    [dbo].SubmissionByUser WITH (NOLOCK) 
  WHERE 
    SubmissionID = @SubmissionID
) BEGIN INSERT INTO [dbo].SubmissionByUser (
  UserId, submissionId, SubmissionDate, 
  IsSubmitted, CompanyID
) 
VALUES 
  (
    @SPUserID, 
    @SubmissionID, 
    GETDATE(), 
    @IsSubmitted, 
    @CompanyID
  );
END ELSE BEGIN 
UPDATE 
  [dbo].SubmissionByUser 
SET 
  UserId = @SPUserID, 
  SubmissionID = @SubmissionID, 
  SubmissionDate = GETDATE(), 
  IsSubmitted = @IsSubmitted 
WHERE 
  submissionId = @SubmissionID;
END;
END EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID, 
'Submitted By Talent Arbor Team', 
@UserID, 
@SubmissionComment;
EXEC [dbo].[USP_SC_IU_SingleSelection] 3 --Submission        
, 
@SelectionID, 
@CompanyID;
DECLARE @SubmissionResume INT = 0;
IF (@FileContent IS NOT NULL) BEGIN INSERT INTO [dbo].SubmissionResume (
  CandidateID, 
  [FileName], 
  FileExtension, 
  FileType, 
  FileContent, 
  CreatedBy, 
  CreatedDate, 
  ModifiedBy, 
  ModifiedDate, 
  CompanyID --Added by Drashti on 31st may 2017        
  ) 
VALUES 
  (
    @CandidateID, 
    REPLACE(@FileName, ',', ''), 
    @FileExtension, 
    @FileType, 
    @FileContent, 
    @UserID, 
    GETDATE(), 
    @UserID, 
    GETDATE(), 
    @CompanyID --Added by Drashti on 31st may 2017            
    ) 
SELECT 
  @SubmissionResume = IDENT_CURRENT('SubmissionResume') IF (@SubmissionResume > 0) BEGIN IF NOT EXISTS (
    SELECT 
      1 
    FROM 
      SelectionResumeTxn WITH (NOLOCK) 
    WHERE 
      SelectionID = @SelectionID
  ) BEGIN INSERT INTO [dbo].SelectionResumeTxn (SelectionID, ResumeID) 
VALUES 
  (@SelectionID, @SubmissionResume) END END IF(
    @ResumeID is not null 
    AND @ResumeID > 0
  ) BEGIN IF(
    Exists (
      select 
        1 
      from 
        SelectionResumeTxn WITH(NOLOCK) 
      where 
        selectionID = @SelectionID
    )
  ) BEGIN 
UPDATE 
  [dbo].SelectionResumeTxn 
SET 
  ResumeID = @ResumeID 
WHERE 
  SelectionID = @SelectionID END ELSE if(
    NOT Exists (
      select 
        1 
      from 
        SelectionResumeTxn WITH(NOLOCK) 
      where 
        selectionID = @SelectionID
    )
  ) BEGIN INSERT INTO [dbo].SelectionResumeTxn (SelectionID, ResumeID) 
VALUES 
  (@SelectionID, @ResumeID) END END END 
SELECT 
  @SubmissionID;
SET 
  NOCOUNT OFF;
END TRY BEGIN CATCH EXEC uspErrorHandling;
END CATCH;
END;

GO

