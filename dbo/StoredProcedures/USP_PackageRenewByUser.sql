CREATE PROCEDURE [dbo].[USP_PackageRenewByUser]
-- =============================================
-- Author:		SANDIP PATEL
-- Create date:	09/NOV/2017
-- Description:	INSERT RENEWAL DATA IN PACKAGEMEMBERSHIP TABLE.
-- Parameters: 
    -- EXEC USP_PackageRenewByUser 5, 1, '2017-11-09 06:20:13.563', '2017-12-09 06:20:13.563',  1
-- =============================================
	   @CompanyID int = 0 ,
	   @ServiceOfferID INT = 0,
	   @MembershipStartDate DATETIME = NULL,
	   @MembershipEndDate DATETIME = NULL,
	   @RenewBy INT = 0
AS
BEGIN
         SET NOCOUNT ON;
         -- Insert statements for procedure here
         BEGIN TRY
             BEGIN TRANSACTION;
					   
				IF EXISTS (Select 1 from PackageMembership Where CompanyID = @CompanyID AND IsActive = 1)
				    BEGIN
					   UPDATE PackageMembership SET IsActive = 0 WHERE CompanyID = @CompanyID AND  IsActive = 1
					END
				INSERT INTO [dbo].[PackageMembership]
					([CompanyID]
					,[ServiceOfferID]
					,[MembershipStartDate]
					,[MembershipEndDate]
					,[RenewDate]
					,[RenewBy]
					,[IsActive])
				VALUES
					(@CompanyID
					,@ServiceOfferID
					,@MembershipStartDate
					,@MembershipEndDate
					,GETDATE()
					,@RenewBy
				,1)
				    
			 COMMIT TRANSACTION;
			 SELECT @CompanyID AS CompanyID

		  END TRY
		  BEGIN CATCH
			 IF @@TRANCOUNT > 0
				BEGIN
				    ROLLBACK TRANSACTION;
				END    
				EXEC uspErrorHandling
			 SELECT 0 AS CompanyID
		  END CATCH

END

GO

