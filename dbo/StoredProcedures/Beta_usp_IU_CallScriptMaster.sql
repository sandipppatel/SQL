


CREATE PROCEDURE [Beta_usp_IU_CallScriptMaster]
-- =============================================
--Author		: Nikita
--Created On	: 12/01/2015
--Description	: [Usp_IU_CallScriptMaster]
--Parameters	: exec Usp_IU_CallScriptMaster 1,N'TR CALL SCRIPT',N'TR CALL SCRIPT',	1
-- =============================================
	 @CallScriptID int=0
	,@CallScriptTitle varchar(100)=null
	,@CallScriptDescription varchar(500)=null
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@CallScriptTitle IS NOT NULL
					AND @CompanyID<>0
					AND EXISTS (SELECT 1 FROM CompanyMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID))--CHECK FOR FK
				BEGIN
					IF (@CallScriptID=0 OR
						Not EXISTS (SELECT 1 FROM CallScriptMaster WITH(NOLOCK) WHERE CallScriptID=@CallScriptID))
						BEGIN
							INSERT INTO [dbo].CallScriptMaster
							(
								CallScriptTitle
								,CallScriptDescription
								,CompanyID
							)
							VALUES
							(
								 RTRIM(LTRIM(@CallScriptTitle))
								,RTRIM(LTRIM(@CallScriptDescription))
								,@CompanyID
							)				
							SET @ID=IDENT_CURRENT('CallScriptMaster')							
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].CallScriptMaster SET	
								CallScriptTitle=RTRIM(LTRIM(@CallScriptTitle))
								,CallScriptDescription=RTRIM(LTRIM(@CallScriptDescription))
								,CompanyID=@CompanyID
								WHERE CallScriptID=@CallScriptID
							SET @ID = @CallScriptID
						END
					
				END
		Select @ID
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

