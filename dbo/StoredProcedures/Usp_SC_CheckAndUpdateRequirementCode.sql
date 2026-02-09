CREATE PROCEDURE[dbo].[Usp_SC_CheckAndUpdateRequirementCode]    

-- =============================================            
-- Author:  Aravindhan. R            
-- Create date: 7 Jully 2025            
-- Description: Check for requirement code on creation and update
-- EXEC Usp_SC_CheckAndUpdateRequirementCode 45408,13,3               
-------------------------------------------------------------------------------            
--Sr.No      Updated date    Updated By   Description             
        
-- =============================================            
-- Add the parameters for the stored procedure here            

    @RequirementID INT,
    @ClientID INT,
    @TalentChannelID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExpectedRequirementCode VARCHAR(100);
    DECLARE @CurrentRequirementCode VARCHAR(100);
    DECLARE @ShortName VARCHAR(100);

    -- 1. Get Client ShortName
    SELECT @ShortName = 
        CASE WHEN ShortName IS NOT NULL AND ShortName <> '' THEN CONCAT(ShortName, '-') ELSE '' END
    FROM ClientMaster WITH (NOLOCK)
    WHERE ClientID = @ClientID;

    -- 2. Generate Expected Full RequirementCode
    SET @ExpectedRequirementCode = CONCAT(
        'TA-',
        CASE   
            WHEN @TalentChannelID = 2 THEN 'SA'  
            WHEN @TalentChannelID = 3 THEN 'SP'  
            ELSE 'XX'  
        END,
        '-',
        @ShortName,
        @RequirementID
    );

    -- 3. Fetch Current RequirementCode from DB
    SELECT @CurrentRequirementCode = RequirementCode
    FROM RequirementMaster WITH (NOLOCK)
    WHERE RequirementID = @RequirementID;

    -- 4. Compare and update if mismatched
    IF @CurrentRequirementCode IS NULL OR @CurrentRequirementCode <> @ExpectedRequirementCode
    BEGIN
        UPDATE RequirementMaster
        SET RequirementCode = @ExpectedRequirementCode
        WHERE RequirementID = @RequirementID;
    END

    -- 5. Return the final RequirementCode
    SELECT 
        @RequirementID AS RequirementID,
        @ExpectedRequirementCode AS FinalRequirementCode;
END

GO

