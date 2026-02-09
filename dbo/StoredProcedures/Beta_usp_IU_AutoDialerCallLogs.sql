CREATE PROCEDURE [dbo].[Beta_usp_IU_AutoDialerCallLogs]      
-- =============================================      
-- Author        : Final Patel      
-- Create date   : 2025-04-09      
-- Description   : Insert or Update AutoDialer Call Logs based on TwilioCallSID      
-- Parameters    : EXEC [dbo].[Beta_usp_IU_AutoDialerCallLogs]       
--                   @TwilioCallSID = 'CA123456789',       
--                   @MultipleSelectionID = 1001,       
--                   @CallStatusID = 1,       
--                   @CallStartTime = GETDATE(),       
--                   @CallEndTime = GETDATE(),       
--                   @UserID = 101,       
--                   @UserPhoneNumber = '1234567890',       
--                   @CandidatePhoneNumber = '9876543210',       
--                   @IsAnsweredByHuman = 1,       
--                   @RequirementCallingScriptTxnID = 201,       
--                   @RequirementVoiceNoteTxnID = 301,       
--                   @IsActive = 1,       
--                   @CreatedBy = 101 

-- Srno       Updated On              Updated By           Desc
-- 1          26Aug2025           Sandip Patel       Add Getdate if @CallStartTime value is NULL
--                                                      AND Try catch block for errorhandling.                                 
-- =============================================      
      
    @TwilioCallSID NVARCHAR(50),      
    @MultipleSelectionID INT,      
    @CallStatusID INT = NULL,      
    @CallStartTime DATETIME = NULL,      
    @CallEndTime DATETIME = NULL,      
    @UserID INT,      
    @UserPhoneNumber NVARCHAR(20) = NULL,      
    @CandidatePhoneNumber NVARCHAR(20) = NULL,      
    @IsAnsweredByHuman BIT = NULL,      
    @RequirementCallingScriptTxnID INT = NULL,      
    @RequirementVoiceNoteTxnID INT = NULL,      
    @IsActive BIT = NULL,      
    @CreatedBy INT,      
    @ModifiedBy INT = NULL      
AS      
BEGIN      
    BEGIN TRY            
    SET NOCOUNT ON;  
      
    DECLARE @AutoDialerCallLogID INT;      
      
    -- Retrieve existing record      
    DECLARE @ExistingRecord TABLE (      
        AutoDialerCallLogID INT,      
        CallStatusID INT,      
        CallStartTime DATETIME,      
        CallEndTime DATETIME,      
        UserPhoneNumber NVARCHAR(20),      
        CandidatePhoneNumber NVARCHAR(20),      
        IsAnsweredByHuman BIT,      
        RequirementCallingScriptTxnID INT,      
        RequirementVoiceNoteTxnID INT,      
        IsActive BIT,      
        CreatedBy INT,      
        CreatedDate DATETIME      
    );      
      
    INSERT INTO @ExistingRecord      
    SELECT      
        AutoDialerCallLogID,      
        CallStatusID,      
        CallStartTime,      
        CallEndTime,      
        UserPhoneNumber,      
        CandidatePhoneNumber,      
        IsAnsweredByHuman,      
        RequirementCallingScriptTxnID,      
        RequirementVoiceNoteTxnID,      
        IsActive,      
        CreatedBy,      
        CreatedDate      
    FROM AutoDialerCallLogs WITH (NOLOCK)      
    WHERE TwilioCallSID = @TwilioCallSID;      
      
    IF EXISTS (SELECT 1 FROM @ExistingRecord)      
    BEGIN      
        -- Get existing ID      
        SELECT TOP 1 @AutoDialerCallLogID = AutoDialerCallLogID FROM @ExistingRecord;      
      
        -- Update existing record with provided values or retain existing ones      
        UPDATE a      
        SET      
            CallStatusID = COALESCE(@CallStatusID, e.CallStatusID),      
            CallStartTime = COALESCE(@CallStartTime, e.CallStartTime),      
            CallEndTime = COALESCE(@CallEndTime, e.CallEndTime),      
            UserPhoneNumber = COALESCE(@UserPhoneNumber, e.UserPhoneNumber),      
            CandidatePhoneNumber = COALESCE(@CandidatePhoneNumber, e.CandidatePhoneNumber),      
            IsAnsweredByHuman = COALESCE(@IsAnsweredByHuman, e.IsAnsweredByHuman),      
            RequirementCallingScriptTxnID = COALESCE(@RequirementCallingScriptTxnID, e.RequirementCallingScriptTxnID),      
            RequirementVoiceNoteTxnID = COALESCE(@RequirementVoiceNoteTxnID, e.RequirementVoiceNoteTxnID),      
            ModifiedDate = GETDATE(),      
            ModifiedBy = COALESCE(@ModifiedBy, @UserID)      
        FROM AutoDialerCallLogs a      
        INNER JOIN @ExistingRecord e ON a.AutoDialerCallLogID = e.AutoDialerCallLogID;      
    END      
    ELSE      
    BEGIN      
        -- Insert new record      
        INSERT INTO AutoDialerCallLogs (      
            TwilioCallSID, MultipleSelectionID, CallStatusID, CallStartTime, CallEndTime,      
            UserID, UserPhoneNumber, CandidatePhoneNumber, IsAnsweredByHuman,      
            RequirementCallingScriptTxnID, RequirementVoiceNoteTxnID, IsActive,      
            CreatedDate, CreatedBy, ModifiedDate, ModifiedBy      
        )      
        VALUES (      
            @TwilioCallSID, @MultipleSelectionID, @CallStatusID, ISNULL(@CallStartTime, GETDATE()), @CallEndTime,      
            @UserID, @UserPhoneNumber, @CandidatePhoneNumber, @IsAnsweredByHuman,      
            @RequirementCallingScriptTxnID, @RequirementVoiceNoteTxnID, 1,      
            GETDATE(), @UserID, GETDATE(), @UserID      
        );      
      
        -- Return the newly inserted ID      
        SET @AutoDialerCallLogID = SCOPE_IDENTITY();      
    END      
      
    -- Return ID      
    SELECT @AutoDialerCallLogID AS AutoDialerCallLogID;    
    SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;     
END;

GO

