
CREATE PROCEDURE [Beta_usp_IU_ViewMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 10-05-2018
-- Description	: Insert or update ViewMaster for individual 
-- =============================================
 @ViewID INT=0
,@ViewName VARCHAR(100)= NULL
,@ViewPath VARCHAR(500)=NULL
,@ViewContent NVARCHAR(MAX) = NULL
,@ViewScope VARCHAR(50)=NULL
,@ClientAccountTypeID INT=NULL
,@TemplateTypeID INT=NULL
,@CompanyID TINYINT=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@ViewPath<>'' and @ViewPath is not null)
			BEGIN
				IF (@ViewID =0 or NOT EXISTS (SELECT 1 FROM ViewMaster WHERE ViewPath = ViewPath ))
					BEGIN
						INSERT INTO [dbo].ViewMaster (
							ViewName
							,ViewPath
							,ViewContent
							,ViewScope
							,ClientAccountTypeID
							,TemplateTypeID
							,CompanyID
						)
						VALUES (
							RTRIM(LTRIM(@ViewName))
							,RTRIM(LTRIM(@ViewPath))
							,@ViewContent
							,@ViewScope
							,@ClientAccountTypeID
							,@TemplateTypeID
							,@CompanyID
							)

						SET @ID = IDENT_CURRENT('ViewMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].ViewMaster SET 
							ViewContent= @ViewContent
							,ViewScope=@ViewScope
							,ViewName=@ViewName
							,ViewPath=@ViewPath
							,ClientAccountTypeID=@ClientAccountTypeID
							,TemplateTypeID=@TemplateTypeID
							,CompanyID=@CompanyID
						WHERE ViewID= @ViewID

						SET @ID = @ViewID
					END
			END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

