
CREATE PROCEDURE[Usp_SC_IU_CandidateReferral]
	-- =============================================
	-- Author		: Suchit Khunt
	-- Create date	: 16-03-2022
	-- Replica	: Usp_IU_CandidateReferral
	-- Description	: Insert or update CandidateReferral and InvoiceDetail  
	-- =============================================
		  @CandidateReferredByID int = 0
		 ,@CandidateID int  = 0
           ,@ReferredName  varchar(250)  = NULL
           ,@ReferredEmail  varchar(250) = NULL
           ,@ReferredPhone  varchar(15) = NULL
           ,@ReferredRelationship  varchar(50) = NULL 
           ,@ClientID INT = 0
           ,@IsRCIEmployee  bit = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 

		 IF (@ReferredName IS NOT NULL OR @ReferredEmail  IS NOT NULL OR @ReferredPhone  IS NOT NULL)
			BEGIN
 
			IF ( NOT EXISTS ( SELECT 1 FROM CandidateReferral WITH (NOLOCK)
						WHERE CandidateReferredByID = @CandidateReferredByID and CandidateID = @CandidateID  
						))
			BEGIN
						 INSERT INTO [dbo].[CandidateReferral]
							([CandidateID]
							,[ReferredName]
							,[ReferredEmail]
							,[ReferredPhone]
							,[ReferredRelationship]
							,[ClientID]
							,[IsRCIEmployee])
					    VALUES
							(@CandidateID
							,@ReferredName
							,@ReferredEmail
							,REPLACE(@ReferredPhone,'-','')
							,@ReferredRelationship
							,@ClientID
							,@IsRCIEmployee)

				 

			END
			ELSE
			BEGIN
				
				UPDATE [dbo].[CandidateReferral]
					  SET [CandidateID] = @CandidateID
						,[ReferredName] = @ReferredName
						,[ReferredEmail] = @ReferredEmail
						,[ReferredPhone] = REPLACE(@ReferredPhone,'-','')
						,[ReferredRelationship] = @ReferredRelationship
						,[ClientID] = @ClientID
						,[IsRCIEmployee] = @IsRCIEmployee
					WHERE  CandidateReferredByID = @CandidateReferredByID and CandidateID = @CandidateID  
					 
			END
  
			END
		ELSE
			 BEGIN
				IF ( EXISTS ( SELECT 1 FROM CandidateReferral WITH (NOLOCK)
						WHERE CandidateReferredByID = @CandidateReferredByID and CandidateID = @CandidateID  
						    ))
			     BEGIN
				    DELETE FROM CandidateReferral  
						WHERE CandidateReferredByID = @CandidateReferredByID and CandidateID = @CandidateID  
			     END 
			 END		
		 
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

