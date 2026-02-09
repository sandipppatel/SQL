
CREATE PROCEDURE[USP_SC_GetJobRequisitionNumber]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 6th June 2022
-- Description: Get Job Requisition No
-- EXEC USP_SC_GetJobRequisitionNumber 3462

-- =============================================
-- Add the parameters for the stored procedure here
@ClientID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
			DECLARE @RequirementCode VARCHAR(500) = ''
			DECLARE @RequirementCode_Display VARCHAR(500) = ''	

			SET @RequirementCode= (SELECT Concat('TA-SA-',CASE WHEN CM.ParentClientID<>''  THEN (SELECT CASE WHEN ShortName<>'' THEN Concat(ShortName ,'_') ELSE '' END FROM ClientMaster where ClientID = CM.ParentClientID) ELSE '' END, CASE WHEN CM.ShortName<>'' THEN Concat(CM.ShortName,'-') else '' END,
			(SELECT 
				CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN 
					(SELECT TOP 1 (isnull(RequirementID,0)+1)  from RequirementMaster WITH (NOLOCK) order by RequirementID desc)
				ELSE 1 END)
			) AS RequirementCode
			FROM ClientMaster CM  WITH (NOLOCK)
			WHERE CM.ClientID = @ClientID)

			
			IF EXISTS (SELECT 1 from ClientMaster where email like '%rangam.com%' and ClientID=@ClientID)
			BEGIN	
				SELECT @RequirementCode,@RequirementCode
			END
			ELSE
			BEGIN
				SET @RequirementCode_Display = (SELECT Concat('TA-',
				(SELECT 
					CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN 
						(SELECT TOP 1 (isnull(RequirementID,0)+1)  from RequirementMaster WITH (NOLOCK) order by RequirementID desc)
					ELSE 1 END)
				) AS RequirementCode
				FROM ClientMaster CM  WITH (NOLOCK)
				WHERE CM.ClientID = @ClientID)

				SELECT @RequirementCode_Display,@RequirementCode
			END						
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

