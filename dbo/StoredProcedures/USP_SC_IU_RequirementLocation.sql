

CREATE PROCEDURE [USP_SC_IU_RequirementLocation]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Insert/update RequirementLocation
-- Parameters	:	Exec [usp_IU_RequirementLocation] 0, TestAdd1, Testadd2, 0, 28316
-- =============================================
	-- Add the parameters for the stored procedure here		
		@AddressID INT = 0        
		,@Address1 VARCHAR(200)=NULL
		,@Address2  VARCHAR(200)=NULL
		,@ZIPCode NVARCHAR(8)=NULL
		,@ZIPCodeID INT= 0
		,@RequirementID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF @ZIPCode IS NOT NULL OR @ZIPCode <> ''
		BEGIN		
			DECLARE @ID INT = 0 ;

			IF(@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)
            BEGIN
                SELECT TOP 1 @ZIPCodeID = zipcodeid
                FROM zipcodemaster WITH (nolock)
                WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
            END;


			IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 				BEGIN
					EXEC  dbo.Usp_SC_IU_AddressMaster @Address1,@Address2,@ZIPCodeID,@AddressID,1,@ID OUTPUT			
					IF @ID <> 0 
						BEGIN
							SET @AddressID = @ID
							IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID and AddressID = @AddressID)
 								BEGIN
									INSERT INTO  RequirementLocation(AddressID,RequirementID)
									VALUES(@AddressID,@RequirementID)
								END
						END 
				END
			ELSE
				BEGIN
					SELECT @AddressID=AddressID  FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID
					EXEC  dbo.Usp_SC_IU_AddressMaster @Address1,@Address2,@ZIPCodeID,@AddressID,1,@ID OUTPUT			
				END
		END
	ELSE
		BEGIN
			DELETE FROM RequirementLocation WHERE RequirementID =@RequirementID 
			DELETE FROM AddressMaster WHERE AddressID = @AddressID
		END
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

