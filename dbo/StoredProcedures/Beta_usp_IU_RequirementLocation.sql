


CREATE PROCEDURE [Beta_usp_IU_RequirementLocation]
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description: Insert/update RequirementLocation
	-- Parameters	:	Exec [usp_IU_RequirementLocation] 0, TestAdd1, Testadd2, 0, 28316
-- =============================================
/*=============================================
Update History :-
----------------------------------------------------------------------------------------------------
SrNo. UpdatedDate	UpdatedBy		Description
1	  04 Aug 2023	Sweta Rana		@IsRemoteLocation=0 condition was commented on line48 , uncommented the same to save req without zipcode when job is remote
2	  10 Aug 2023	Shailesh Desai	If Job is Remote and Zipcode not there We don't show When Zip Code is there we do entry with Remote Location also As per Ekta Request
*/



@Address1 VARCHAR(200)=NULL
,@Address2  VARCHAR(200)=NULL
,@ZIPCode NVARCHAR(15)=NULL
,@ZIPCodeID INT=NULL
,@RequirementID INT = 0 
,@IsRemoteLocation BIT= 0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;	
	
	DECLARE @AddressID INT=0

	IF(@ZIPCodeID = 0)
		BEGIN		
			SELECT TOP 1 @ZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
				WHERE  ZIPCode = RTRIM(LTRIM(@ZIPCode)) 		
		END
	--SET AddressID for requirement
	SELECT @AddressID=AddressID  FROM RequirementLocation WITH (NOLOCK) WHERE RequirementID = @RequirementID					
	
	IF(@ZIPCodeID > 0 AND @IsRemoteLocation=0) --04 Aug 2023 Sweta Rana --Did not allow to remove zipcode when job is remote
		BEGIN		
			IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) 
				WHERE RequirementID = @RequirementID)
 			BEGIN
				INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
					VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,@CompanyID) 

                SET @AddressID=IDENT_CURRENT('AddressMaster') 
				IF @AddressID > 0 
					BEGIN
						INSERT INTO  RequirementLocation(AddressID,RequirementID,CompanyID )
						VALUES(@AddressID,@RequirementID,@CompanyID )
					END 
				END
			ELSE
				BEGIN
					UPDATE [dbo].[AddressMaster] 
						SET Address1 = RTRIM(LTRIM(@Address1)) 
							,Address2 = RTRIM(LTRIM(@Address2)) 
							,ZIPCodeID = @ZIPCodeID
							,CompanyID=@CompanyID
						WHERE  AddressID = @AddressID 					
				END
		END
	
	ELSE IF(@ZIPCode IS NOT NULL AND @ZIPCodeID > 0)
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementLocation WITH (NOLOCK) 
				WHERE RequirementID = @RequirementID)
 			BEGIN
				INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
					VALUES ( RTRIM(LTRIM(@Address1)),RTRIM(LTRIM(@Address2)),@ZIPCodeID,@CompanyID) 

                SET @AddressID=IDENT_CURRENT('AddressMaster') 
				IF @AddressID > 0 
					BEGIN
						INSERT INTO  RequirementLocation(AddressID,RequirementID,CompanyID )
						VALUES(@AddressID,@RequirementID,@CompanyID )
					END 
				END
			ELSE
				BEGIN
					UPDATE [dbo].[AddressMaster] 
						SET Address1 = RTRIM(LTRIM(@Address1)) 
							,Address2 = RTRIM(LTRIM(@Address2)) 
							,ZIPCodeID = @ZIPCodeID
							,CompanyID=@CompanyID
						WHERE  AddressID = @AddressID 					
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

