
CREATE PROCEDURE[Usp_SC_GetAll_StateMaster_TraditioalStaffing]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 17/01/2022
-- Description	: Get All Record of StateMaster from SourceAbled and SourcePros
-- Parameters	: Exec [Usp_SC_GetAll_StateMaster_TraditioalStaffing] 
-- =============================================
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @Table TABLE(StateID INT, StateName VARCHAR(100), CNT INT)
		
		;WITH CTE AS ( SELECT DISTINCT LTRIM(RTRIM(SM.StateName)) AS StateName,SM.StateID,(SELECT MAX(StateID) FROM StateMaster WITH(NOLOCK)) AS MaxVal
			FROM dbo.StateMaster SM WITH (NOLOCK)	
			INNER JOIN CountryMaster CM WITh(NOLOCK) ON SM.CountryID = CM.CountryID
		)
		, CTE2 AS (
			Select DISTINCT StateID
			,StateName
			,ROW_NUMBER() OVER(PARTITION BY  StateID,StateName ORDER BY StateID) AS DuplicateCount
			FROM CTE
			UNION 
			SELECT DISTINCT SSM.StateID + (SELECT TOP 1 MaxVal FROM CTE) AS MaxVal,LTRIM(RTRIM(SSM.StateName))  AS StateName,
            ROW_NUMBER() OVER(PARTITION BY  StateID,StateName ORDER BY StateID) AS DuplicateCount
			FROM TalentArbor.dbo.StateMaster SSM WITH (NOLOCK) 
			INNER JOIN TalentArbor.dbo.CountryMaster CM WITh(NOLOCK) 
				ON SSM.CountryID = CM.CountryID 
			WHERE NOT EXISTS(SELECT 1 FROM CTE S WITH(NOLOCK) WHERE LTRIM(RTRIM(SSM.StateName)) = LTRIM(RTRIM(S.StateName))))
			
			INSERT INTO @Table
			SELECT * FROM CTE2 WHERE DuplicateCount <= 1		
			
		SELECT DISTINCT StateName as Name,StateID as LocationID
		FROM @Table
		ORDER BY StateID ASC

	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

