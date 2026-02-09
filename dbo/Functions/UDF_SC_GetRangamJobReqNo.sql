
CREATE FUNCTION [dbo].[UDF_SC_GetRangamJobReqNo]
(
 @ClientID INT = 0,
 @RequirementID INT = 0
)
-- =============================================
-- Author:		SUNIL PATEL
-- Create date:	6th June 2022
-- Description:	GEt Job Requistion Number
-- EXEC command	: SELECT * FROM UDF_SC_GetRangamJobReqNo(190,47399) 
-- =============================================  
RETURNS @Result TABLE (RequirementCode VARCHAR(500),RequirementCode_Display VARCHAR(500)) 
AS  
BEGIN

		DECLARE @RequirementCode VARCHAR(500) = ''
		DECLARE @RequirementCode_Display VARCHAR(500) = ''	

		IF @RequirementID = 0
		BEGIN
			SET @RequirementCode= (SELECT Concat('TA-SP-',CASE WHEN CM.ShortName<>'' THEN Concat(CM.ShortName,'-') else '' END,
			(SELECT 
				CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN 
					(SELECT TOP 1 (isnull(RequirementID,0)+1)  FROM RequirementMaster WITH (NOLOCK) order by RequirementID desc)
				ELSE 1 END)
			) AS RequirementCode	
			FROM ClientMaster CM  WITH (NOLOCK)
			WHERE CM.ClientID = @ClientID)		
		END
		ELSE
		BEGIN
			SET @RequirementCode= (SELECT RequirementCode from RequirementMaster  WITH (NOLOCK) WHERE RequirementID=@RequirementID)
		END
			
		IF EXISTS (SELECT 1 from ClientMaster where email like '%rangam.com%' and ClientID=@ClientID) OR (SELECT SUBSTRING(RequirementCode, 1, 2) FROM RequirementMaster where RequirementID = @RequirementID) <> 'TA'
		BEGIN	
			INSERT INTO @Result
				SELECT @RequirementCode,@RequirementCode
		END
		ELSE
		BEGIN
			IF @RequirementID = 0
			BEGIN
				SET @RequirementCode_Display = (SELECT Concat('TA-',
						(SELECT 
							CASE WHEN (select count(1) from RequirementMaster  WITH (NOLOCK))> 0 THEN 
								(SELECT TOP 1 (isnull(RequirementID,0)+1)  FROM RequirementMaster WITH (NOLOCK) order by RequirementID desc)
							ELSE 1 END)
						) AS RequirementCode	
						FROM ClientMaster CM  WITH (NOLOCK)
						WHERE CM.ClientID = @ClientID)
			END
			ELSE
			BEGIN
				
					SET @RequirementCode_Display = (SELECT Concat(SUBSTRING(RequirementCode,0,CHARINDEX('-',RequirementCode,0)),'-',right(RequirementCode, charindex('-', reverse(RequirementCode)) - 1))
												FROM RequirementMaster where RequirementID = @RequirementID)
				

			END

			INSERT INTO @Result
				SELECT @RequirementCode,@RequirementCode_Display
		END	
 RETURN
END

GO

