CREATE PROCEDURE [Beta_usp_IU_AlternatePointOfContact]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 08/16/2021
-- Description	: update the consultants emergency point of contact
-- =============================================
@BackgroundAndDrugCheckID INT =0	
,@AlternateName	VARCHAR(100)=null
,@AlternateEmail	VARCHAR(255)=null
,@AlternateContact	VARCHAR(20)=null
,@RelationshipOfContact	VARCHAR(50)=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
				DECLARE @CompanyID TINYINT=0
				
				SELECT @CompanyID=CompanyID FROM HiringBackgroundAndDrugCheck WITH(NOLOCK) 
				WHERE BackgroundAndDrugCheckID=@BackgroundAndDrugCheckID
						
				--AlternatePointOfContact
				IF(@BackgroundAndDrugCheckID>0 AND @CompanyID>0)
					BEGIN
						IF NOT EXISTS(SELECT  1 FROM AlternatePointOfContact WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BackgroundAndDrugCheckID)
							BEGIN
								INSERT INTO AlternatePointOfContact(ContactName,ContactNumber,Email,RelationshipOfContact,BackgroundAndDrugCheckID,CompanyID)
									VALUES(@AlternateName,@AlternateContact,@AlternateEmail,@RelationshipOfContact,@BackgroundAndDrugCheckID,@CompanyID)
							END
						ELSE
							BEGIN
								UPDATE  AlternatePointOfContact SET ContactName=@AlternateName	
								,ContactNumber=@AlternateContact
								,Email=@AlternateEmail
								,RelationshipOfContact=@RelationshipOfContact
									WHERE BackgroundAndDrugCheckID= @BackgroundAndDrugCheckID AND CompanyID=@CompanyID
							END
					END
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

