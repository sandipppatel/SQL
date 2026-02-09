

CREATE PROCEDURE [Beta_usp_IU_DepartmentMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert or update DepartmentMaster for individual 
/*
	Parameters	: Exec [Usp_IU_DepartmentMaster] 1,N'Information Technology',N'Department of Information Technology'
*/
-- =============================================
	@DepartmentID INT = 0
	,@DepartmentName VARCHAR(100) = NULL
	,@DepartmentDescription VARCHAR(250) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@DepartmentName <> ''
				AND @DepartmentName IS NOT NULL
				)
		BEGIN
			IF (@DepartmentID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM DepartmentMaster WITH (NOLOCK)
						WHERE DepartmentID = @DepartmentID
						)
					)
			BEGIN
				INSERT INTO [dbo].DepartmentMaster (
					DepartmentName
					,DepartmentDescription
					,CompanyID
					)
				VALUES (
					 RTRIM(LTRIM(@DepartmentName))
					,RTRIM(LTRIM(@DepartmentDescription))
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('DepartmentMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].DepartmentMaster
				SET DepartmentName = RTRIM(LTRIM(@DepartmentName))
					,DepartmentDescription = RTRIM(LTRIM(@DepartmentDescription))
					,CompanyID=@CompanyID
				WHERE DepartmentID = @DepartmentID

				SET @ID = @DepartmentID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

