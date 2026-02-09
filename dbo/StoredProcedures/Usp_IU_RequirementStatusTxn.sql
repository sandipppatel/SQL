
CREATE PROCEDURE [Usp_IU_RequirementStatusTxn] 


 --=============================================
 --	Author		: Sandip Patel
 --	Create date	: 04-11-2015
 --	Description	: Insert/update RequirementStatusTxn
/*
	Parameters	: Exec [usp_IU_RequirementStatusTxn] 2, 28416
 
Exec [usp_IU_RequirementStatusTxn] 2, 28416
----Select  RequirementID from RequirementStatusTxn  group By RequirementID having count(RequirementID)>1
----Select  RequirementID from RequirementDates  group By RequirementID having count(RequirementID)>1
--select * from RequirementStatusTxn Where RequirementID  =28416
--select * from RequirementDates Where RequirementID  =28416
 ============================================= */

 @StatusID	int = 0,
 @RequirementID int = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	
	IF @StatusID <> 0
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementStatusTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 			BEGIN
				INSERT INTO  RequirementStatusTxn 
					   (StatusID, ModifiedStatusDate
					   ,RequirementID)
					VALUES
					   (@StatusID, GETDATE()
					   ,@RequirementID)
			
				---Print 'RequirementDates'	
			 		
					Insert into RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate)
					VALUES(@RequirementID, GETDATE(),GETDATE(), NULL)	   
			 
			END
			ELSE
				BEGIN
					DECLARE @oldStatusId INT =0, @ReOpenDate DATETIME  -------------  Select * from StatusMAster
			
					if (@StatusID IN (1,11))
						BEGIN
							SET @ReOpenDate = GETDATE()
						END
					ELSE
						BEGIN
							SET @ReOpenDate = null
						END
			
					SELECT @oldStatusId= StatusID FROM RequirementStatusTxn WHERE RequirementID = @RequirementID
					IF (@StatusID IN (1,11))
						BEGIN
							IF  EXISTS (SELECT 1 FROM RequirementDates  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
								BEGIN
								--Print 'RequirementDates'	
										UPDATE  RequirementDates SET ReOpenDate = @ReOpenDate
										, ModifiedDate = GETDATE() WHERE RequirementID = @RequirementID
								END 
						END
				ELSE
					BEGIN
							UPDATE  REQUIREMENTDATES SET 
								ModifiedDate = GETDATE() WHERE RequirementID = @RequirementID
					END
			
				--Print 'RequirementStatusTxn'	
				UPDATE RequirementStatusTxn  SET ModifiedStatusDate = GETDATE()  , StatusID = @StatusID
					   WHERE RequirementID = @RequirementID 
			END
		END     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

