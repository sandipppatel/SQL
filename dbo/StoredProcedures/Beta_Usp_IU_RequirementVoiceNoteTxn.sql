-- Author        : Final Patel    
-- Create date   : 2025-08-28    
-- Modified date : 2025-06-17  
-- Description   : Insert or Update Requirement Voice Note Transaction    
--                 Handles ScreenType based on RequirementID:  
--                 - RequirementID NOT NULL: ScreenType = 1  
--                 - RequirementID NULL: ScreenType > 1  
--                 - ScreenType = 2: CombinationID NOT NULL and > 0  
--                 - Modified to only deactivate previous voice notes with same    
--                   CombinationID for ScreenType = 2, keeping others IsActive = 1  
-- Parameters    : EXEC [dbo].[Beta_Usp_IU_RequirementVoiceNoteTxn]     
--                   @RequirementVoiceNoteTxnID = NULL,     
--                   @RequirementID = NULL,     
--                   @UserID = 56,     
--                   @Path = N'/voicenotes/sample.mp3',   
--                   @SummaryMsg = "Summary Message to be displayed on Phone Communication",  
--                   @SmsText = "SMS Text to be sent when  call is bust, no-answer, failed, canceled",  
--                   @ScreenType = 2,    
--                   @CombinationID = 2,    -- Must be > 0 when ScreenType = 2  
--                   @CreatedBy = 999    
-- =============================================    
  
CREATE PROCEDURE [dbo].[Beta_Usp_IU_RequirementVoiceNoteTxn]    
    @RequirementVoiceNoteTxnID INT = NULL, -- If NULL, insert new record; otherwise, update existing    
    @RequirementID INT = NULL,    
    @UserID INT,    
    @Path NVARCHAR(1000),   
 @SummaryMsg VARCHAR(500),   
    @SmsText VARCHAR(700),  
    @ScreenType INT = 0,    
    @CombinationID INT = NULL,    -- New parameter for CombinationID  
    @CreatedBy INT    
AS    
BEGIN    
    SET NOCOUNT ON;    
  
    -- Set ScreenType based on RequirementID  
    IF @RequirementID IS NOT NULL  
        SET @ScreenType = 1;  
    ELSE IF @ScreenType <= 1  
        SET @ScreenType = 2; -- Default to 2 if RequirementID is NULL and ScreenType <= 1  
  
    -- Validate CandidateGroup and CallPurpose based on ScreenType  
    IF @ScreenType = 2  
    BEGIN  
        IF @CombinationID IS NULL OR @CombinationID <= 0  
            SET @CombinationID = 1;    -- Default to 1 if invalid  
    END  
    ELSE  
    BEGIN  
        SET @CombinationID = NULL; -- Set to NULL if ScreenType != 2  
    END  
  
    IF @RequirementVoiceNoteTxnID IS NULL    
    BEGIN    
        -- Mark previous active records as inactive based on ScreenType  
        UPDATE RequirementVoiceNoteTxn    
        SET IsActive = 0,    
            ModifiedBy = @CreatedBy,    
            ModifiedDate = GETDATE()    
        WHERE UserID = @UserID    
          AND IsActive = 1   
          AND (   
              -- For CandidateMatches screen (ScreenType = 1, RequirementID provided)  
              (@RequirementID IS NOT NULL AND RequirementID = @RequirementID AND ScreenType = 1)   
              OR    
              -- For ScreenType = 2, only deactivate same CandidateGroup and CallPurpose  
              (@RequirementID IS NULL AND ScreenType = 2 AND   
               CombinationID = @CombinationID)  
              OR    
              -- For other ScreenType (> 1, excluding 2), deactivate all for same ScreenType  
              (@RequirementID IS NULL AND ScreenType = @ScreenType AND ScreenType > 2)  
          );   
  
        -- Insert new record    
        INSERT INTO RequirementVoiceNoteTxn (  
            RequirementID,   
            UserID,   
            Path,   
   SummaryMsg,  
            SmsText,  
            ScreenType,   
   CombinationID,  
            IsActive,   
            CreatedBy,   
            CreatedDate  
        )    
        VALUES (  
            @RequirementID,   
            @UserID,   
            @Path,   
   @SummaryMsg,  
            @SmsText,  
            @ScreenType,   
   @CombinationID,  
            1,   
            @CreatedBy,   
            GETDATE()  
        );    
  
        -- Return the last inserted ID    
        SELECT SCOPE_IDENTITY() AS RequirementVoiceNoteTxnID;    
 END    
    ELSE    
    BEGIN    
        -- Update existing record    
        UPDATE RequirementVoiceNoteTxn    
        SET Path = @Path,    
            ScreenType = @ScreenType,   
   SummaryMsg = @SummaryMsg,  
            SmsText = @SmsText,  
            CombinationID = @CombinationID,   
            ModifiedBy = @CreatedBy,    
            ModifiedDate = GETDATE()    
        WHERE RequirementVoiceNoteTxnID = @RequirementVoiceNoteTxnID;    
  
        -- Return updated record ID    
        SELECT @RequirementVoiceNoteTxnID AS RequirementVoiceNoteTxnID;    
    END    
END

GO

