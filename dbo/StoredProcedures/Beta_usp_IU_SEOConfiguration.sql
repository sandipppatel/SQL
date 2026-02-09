CREATE PROCEDURE [Beta_usp_IU_SEOConfiguration]
	-- =============================================
	-- Author :Krutitur 
	-- Create date	: 21/04/2023
	-- Description	: Insert or update SEO Configuration for marketiing users role 
	/* Parameters	: Exec [Beta_usp_IU_SEOConfiguration] 
						@SEOConfigurationID INT=0
						,@RequirementID INT=0
						,@PageTitle NVARCHAR(100)='text'
						,@PageDescription VARCHAR(100)='abc'
	*/
	-- =============================================
	--@SEOConfigurationID INT=0
	@CompanyID INT=1
	,@RequirementID INT=0
	,@PageTitle NVARCHAR(50)=null
	,@PageKeywords NVARCHAR(250)=null
	,@PageDescription NVARCHAR(255)=null
	,@UserId INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

				
				IF ( NOT EXISTS (SELECT 1 FROM SEOConfigurationMaster WITH(NOLOCK) WHERE RequirementID = @RequirementID))
					BEGIN
					
						INSERT INTO [dbo].SEOConfigurationMaster (RequirementID,PageTitle,PageDescription,PageKeywords,CreateBy,CreatedDate)
						VALUES (@RequirementID, RTRIM(LTRIM(@PageTitle)),@PageDescription,@PageKeywords,@UserId,GETDATE())

						SET @ID = IDENT_CURRENT('SEOConfigurationMaster')
						 
						
					END
				ELSE
					BEGIN
					
						UPDATE [dbo].SEOConfigurationMaster
							SET PageTitle = RTRIM(LTRIM(@PageTitle)),PageDescription=@PageDescription,PageKeywords=@PageKeywords,
							CompanyID=@CompanyID,ModifiedBy=@UserId,ModifiedDate=GETDATE()
							WHERE RequirementID = @RequirementID
					SET @ID = @RequirementID
					end 
					
						
			
	SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

