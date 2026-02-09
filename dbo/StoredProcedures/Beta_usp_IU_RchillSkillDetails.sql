CREATE PROCEDURE [Beta_usp_IU_RchillSkillDetails]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 04-05-2020
-- Description	: Insert or update SkillDetails 
-- Parameters	: Exec [Beta_usp_IU_RchillSkillDetails]
-- =============================================
@RchilliSkillDetailsID INT =0,
@ClientID INT=0,
@JobTitleID INT=0,
@CategoryID INT=0,
@SkillsRequired Varchar(Max) = Null,
@SkillsPrefered varchar(Max)=NULL,
@Domains varchar(max)=NULL,
@CreatedBy INT = 0,
@CompanyID TINYINT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
	   --IF(@RchilliSkillDetailsID=0)
	   --BEGIN
		INSERT INTO [dbo].[RchilliSkillDetails]
           ([ClientID]
           ,[JobTitleID]
           ,[CategoryID]
           ,[SkillRequired]
           ,[SkillPrefered]
           ,[Domains]
           ,[CreatedBy]
           ,[CreatedDate]
		 ,[CompanyID])
		 Values(@ClientID,
		 @JobTitleID,
		 @CategoryID,
		 @SkillsRequired,
		 @SkillsPrefered,
		 @Domains,
		 @CreatedBy,
		 GETDATE(),
		 @CompanyID)


			SET @ID = IDENT_CURRENT('RchilliSkillDetails')
	   --END
			SELECT @ID
	
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

