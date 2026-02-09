CREATE PROCEDURE [usp_IU_ClientPartner]
-- =============================================
--Author		: Sandip Patel
--Created On	: 14/07/2016
--Description	: [Usp_IU_ClientPartner]
--Parameters	: exec Usp_IU_ClientPartner  
-- =============================================
		 @ClientPartnerID INT =0, 
		 @ClientID INT =0, 
           @FirstName VARCHAR(100) = NULL,
           @LastName VARCHAR(50) = NULL,
           @Email VARCHAR(255) = '',
           @PhoneNumber VARCHAR(12) = NULL,
           @IsActive BIT = 1,
           @IsVMSIncluded BIT = 0,
           @IsHiringMgrIncluded BIT = 0,
           @CreatedORModifiedBy INT = 0,
		   @ServiceFee NUMERIC(9,2) = 0.00,
		   @ServiceFeeType TINYINT = NULL,
		   @OrganizationName varchar(100) = ''
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		 		--START COMMENT				  			
				--IF (@ClientPartnerID IS NOT NULL
				--			AND @ClientID<>0
				--			AND EXISTS (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID)) 
				--		BEGIN
				--			IF (@ClientPartnerID=0 OR
				--				NOT EXISTS (SELECT 1 FROM ClientPartner WITH(NOLOCK) WHERE ClientPartnerID=@ClientPartnerID))
				--END COMMENT
				--Below IF CONDITION added by Nehal T		
					IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM dbo.ClientPartner WITH(NOLOCK)
                           WHERE ClientPartnerID = @ClientPartnerID
                       ))
					   BEGIN
						INSERT INTO [dbo].ClientPartner
							(
								ClientID
								,FirstName
								,LastName
								,PhoneNumber
								,Email
								,IsActive 
								,IsVMSIncluded	
								,IsHiringMgrIncluded
								,CreatedBy
								,CreatedDate
								,ServiceFee
								,ServiceFeeType
								,OrganizationName
							)
						VALUES
							(
								@ClientID
								,@FirstName
								,@LastName
								,@PhoneNumber
								,@Email
								,@IsActive
								,@IsVMSIncluded
								,@IsHiringMgrIncluded
								,@CreatedORModifiedBy
								,GETDATE()
								,@ServiceFee
								,@ServiceFeeType
								,@OrganizationName
							)			
								
							SET @ID=IDENT_CURRENT('ClientPartner')							
						END	
				ELSE
						BEGIN
							UPDATE [dbo].ClientPartner SET	
									ClientID = @ClientID
									,FirstName = @FirstName
									,LastName = @LastName
									,PhoneNumber = @PhoneNumber
									,Email = @Email
									,IsActive = @IsActive
									,IsVMSIncluded = @IsVMSIncluded
									,IsHiringMgrIncluded = @IsHiringMgrIncluded
									,ModifiedBy = @CreatedORModifiedBy
									,ModifiedDate = GETDATE() 
									,ServiceFee = @ServiceFee
									,ServiceFeeType = @ServiceFeeType
									,OrganizationName = @OrganizationName
								WHERE ClientPartnerID=@ClientPartnerID
							
							SET @ID = @ClientPartnerID
						END					
				--END
		Select @ID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

