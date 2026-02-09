-- =============================================           
-- Author        : Final Patel           
-- Create date   : 2025-08-28           
-- Description   : Get latest active voice note for a given RequirementID, UserID, and ScreenType with CombinationID           
-- Parameters    : EXEC [dbo].[Beta_usp_Get_RequirementVoiceNoteTxn]            
--                   @RequirementID = 1,            
--                   @UserID = 101,           
--                   @ScreenType = 1           
--                   OR       
--                   @RequirementID = NULL,            
--                   @UserID = 101,           
--                   @ScreenType = 3        
--                   OR       
--                   @RequirementID = NULL,            
--                   @UserID = 101,           
--                   @ScreenType = 2 ,       
--                   @CombinationID = 1       
-- =============================================      
CREATE   PROCEDURE [dbo].[Beta_usp_Get_RequirementVoiceNoteTxn]           
    @RequirementID INT,           
    @UserID INT,           
    @ScreenType INT=NUll,       
    @CombinationID INT   = 0     
AS           
BEGIN           
    SET NOCOUNT ON;           
        
    -- Fetch the latest active record based on ScreenType logic           
    SELECT TOP 1         
        RequirementVoiceNoteTxnID,         
        RequirementID,         
        UserID,         
        ScreenType,        
        CombinationID,       
        Path,      
		SummaryMsg,       
        SmsText,        
        IsActive,         
        CreatedBy,         
        CreatedDate,         
        ModifiedBy,         
        ModifiedDate          
    FROM RequirementVoiceNoteTxn WITH (NOLOCK)           
    WHERE UserID = @UserID           
      AND IsActive = 1           
      AND (        
          (@ScreenType = 1 AND RequirementID = @RequirementID)  -- For ScreenType 1, match RequirementID        
          OR         
          (@ScreenType = 2 AND ScreenType = @ScreenType AND RequirementID IS NULL AND CombinationID = @CombinationID)       
          OR       
          (@ScreenType > 2 AND ScreenType = @ScreenType AND RequirementID IS NULL)  -- For other ScreenTypes, match ScreenType and RequirementID IS NULL        
      )           
    ORDER BY CreatedDate DESC;           
END;    
    
select * from RequirementVoiceNoteTxn

GO

