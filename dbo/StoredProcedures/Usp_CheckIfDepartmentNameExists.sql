
create PROCEDURE [dbo].[Usp_CheckIfDepartmentNameExists] 
-- =============================================
-- Author     :	Ravisha Joshi
-- Create date: 12 Oct 2022
-- Description:	Check if a departname already exist so there is no duplicate entry in Department Master CAB 8468, .../Replicated from sourceAbled
-- Execution  : EXCU [dbo].[Usp_CheckIfDepartmentNameExists]
-- =============================================
--DECLARE
     @DepartmentName VARCHAR(100) = NULL
	 ,@ClientId INT = 0
	 ,@flag INT = 0
	 ,@DepartmentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF @flag = 0 OR @flag < 0
		BEGIN
			SET @flag = 1
		END

		IF @ClientId IS NULL OR @ClientId < 0
		BEGIN
			SET @ClientId = 0
		END

		IF @DepartmentID IS NULL OR @DepartmentID < 0
		BEGIN
			SET @DepartmentID = 0
		END

		IF (@flag = 1 AND @ClientId = 0)
		BEGIN
			IF (@DepartmentID = 0)
			BEGIN
				IF NOT EXISTS
				(
				SELECT 1 
				FROM DepartmentMaster WITH (NOLOCK)
				WHERE DepartmentName = @DepartmentName 
				--AND  ISNULL(IsDefault,0) = 1 AND DepartmentID NOT IN 
				--(SELECT DISTINCT DepartmentID FROM DepartmentClientTxn)
				)
						BEGIN
							SELECT 0; --Department does not exist
						END;
						ELSE
						BEGIN
							SELECT 2; --Department already exists
						END;
			END
			ELSE --When there is an existing department under different id don't allow editing it to that same name
			BEGIN
				IF NOT EXISTS
				(
				SELECT 1 
				FROM DepartmentMaster WITH (NOLOCK)
				WHERE DepartmentName = @DepartmentName AND  ISNULL(IsDefault,0) = 1 AND DepartmentID <> @DepartmentID AND  DepartmentID NOT IN 
				(SELECT DISTINCT DepartmentID  FROM DepartmentClientTxn WITH (NOLOCK))
				)
						BEGIN
							SELECT 0; --Department does not exist
						END;
						ELSE
						BEGIN
							SELECT 2; --Department already exists
						END;
			END
		END
		IF (@flag = 2 AND @ClientId <> 0)
		BEGIN
			IF (@DepartmentID = 0)
			BEGIN
				IF NOT EXISTS
				(SELECT 1
				FROM DepartmentMaster DM WITH (NOLOCK)
				INNER JOIN DepartmentClientTxn DCT WITH (NOLOCK) ON DM.DepartmentID = DCT.DepartmentID 
				WHERE ISNULL(DM.IsDefault,0) = 0 AND DCT.ClientID = @ClientId AND DM.DepartmentName = @DepartmentName
				UNION
				SELECT 1 
						FROM DepartmentMaster WITH (NOLOCK)
						WHERE DepartmentName = @DepartmentName AND  ISNULL(IsDefault,0) = 1 AND DepartmentID NOT IN 
				(SELECT DISTINCT DepartmentID FROM DepartmentClientTxn)
					)
					BEGIN
						SELECT 0; --Department does not exist
					END;
					ELSE
					BEGIN
						SELECT 2; --Department already exists
					END;
			END
			ELSE --When there is an existing department under different id don't allow editing it to that same name
			BEGIN
				IF NOT EXISTS
				(SELECT 1
				FROM DepartmentMaster DM WITH (NOLOCK)
				INNER JOIN DepartmentClientTxn DCT WITH (NOLOCK) ON DM.DepartmentID = DCT.DepartmentID 
				WHERE ISNULL(DM.IsDefault,0) = 0 AND DCT.ClientID = @ClientId AND DM.DepartmentName = @DepartmentName AND DM.DepartmentID <> @DepartmentID
				UNION
				SELECT 1 
						FROM DepartmentMaster WITH (NOLOCK)
						WHERE DepartmentName = @DepartmentName AND  ISNULL(IsDefault,0) = 1 AND DepartmentID NOT IN 
				(SELECT DISTINCT DepartmentID FROM DepartmentClientTxn)
					)
					BEGIN
						SELECT 0; --Department does not exist
					END;
					ELSE
					BEGIN
						SELECT 2; --Department already exists
					END;
			END
			
		END
		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

