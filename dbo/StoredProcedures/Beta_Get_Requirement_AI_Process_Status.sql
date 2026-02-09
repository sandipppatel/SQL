CREATE   PROCEDURE Beta_Get_Requirement_AI_Process_Status
--Created by --- Abhshek Thakur --- on 4 September 2025
    @RequirementId INT =0       
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM AIDataLake.dbo.RequirementsMetaData  -- Replace with your actual table name
        WHERE RequirementId = @RequirementId
        
    )
    BEGIN
        SELECT 1 AS RecordExists;  -- Record exists
    END
    ELSE
    BEGIN
        SELECT 0 AS RecordExists;  -- Record does not exist
    END
END

GO

