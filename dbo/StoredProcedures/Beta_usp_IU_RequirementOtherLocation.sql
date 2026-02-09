-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description: Insert/update RequirementOtherLocation
-- Parameters	:	Exec [Usp_IU_RequirementOtherLocation] 0, TestAdd1, 30703, 1, 28316, 'testcode','testcomment'
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementOtherLocation]
	-- Add the parameters for the stored procedure here		
		@OtherLocationID int = 0        
		,@OtherAddress VARCHAR(200)=NULL
		,@OtherZIPCode NVARCHAR(15) = NULL
		,@OtherZIPCodeID INT = NULL
		,@StatusID int =0 
		,@RequirementID int = 0 
		,@ActualWorkOrderCode varchar(150) = NULL
		,@OtherLocationComment varchar(500)= NULL
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID int = 0 ;

		DECLARE @AddressID INT=0

		IF(@OtherZIPCodeID = 0)
			BEGIN		
				SELECT TOP 1 @OtherZIPCodeID= ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
					WHERE  ZIPCode = RTRIM(LTRIM(@OtherZIPCode)) 		
			END
		--SET AddressID for requirement
		SELECT @AddressID=AddressID  FROM RequirementOtherLocation WITH (NOLOCK) 
			WHERE RequirementOtherLocationID = @OtherLocationID					
	
	IF(@OtherZIPCodeID > 0) 
		BEGIN
	 		IF(@AddressID<=0)
 				BEGIN
					INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
						VALUES ( RTRIM(LTRIM(@OtherAddress)),NULL,@OtherZIPCodeID,@CompanyID) 

					SET @AddressID=IDENT_CURRENT('AddressMaster')
					IF @AddressID > 0 
						BEGIN
							INSERT INTO  RequirementOtherLocation(AddressID, StatusID,RequirementID,ActualWorkOrderCode, OtherLocationComment,CompanyID )
								VALUES(@AddressID, @StatusID,@RequirementID, @ActualWorkOrderCode, @OtherLocationComment,@CompanyID)
							
							SET @OtherLocationID=IDENT_CURRENT('RequirementOtherLocation')
						END 
				END				
			ELSE
				BEGIN
					UPDATE [dbo].[AddressMaster] 
					SET Address1 = RTRIM(LTRIM(@OtherAddress)) 
						,ZIPCodeID = @OtherZIPCodeID
						,CompanyID=@CompanyID
					WHERE  AddressID = @AddressID 		

					UPDATE RequirementOtherLocation 
					SET StatusID=@StatusID
						,ActualWorkOrderCode= @ActualWorkOrderCode
						,OtherLocationComment = @OtherLocationComment
						,CompanyID=@CompanyID 
					WHERE RequirementOtherLocationID = @OtherLocationID						
				END	
				
				--move requirement to HealthWorks
				IF(@OtherLocationID>0)
					BEGIN
						EXEC Usp_SC_LinkedServer_Push_Requirment_OtherLocation @RequirementOtherLocationID=@OtherLocationID
					END
		END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

