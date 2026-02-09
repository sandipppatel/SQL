
CREATE PROCEDURE [Beta_usp_Service_IU_ProfileCreationFromEmailRcvSvr]
-- =============================================
-- Author:		Haresh
-- Create date: 13-07-2020
-- Description: Insert/update ProfileCreationFromEmailRcvSvr
/*
Parameters	:	

Declare @Id int =0
Exec [Beta_usp_Service_IU_ProfileCreationFromEmailRcvSvr]  2,660427,	1,@Id output

*/
-- =============================================
-- Add the parameters for the stored procedure here		
	   @ProfileCreationID int =0
	  ,@EmailReceiveFromSvcID int =0
	  ,@IsProfileCreated  bit=0
	  ,@CandidateID int =0
	  ,@RequirementCode VARCHAR(150)=NULL
	  ,@CompanyID INT=0
	  ,@IsRchilli BIT=NULL
	  ,@ID int output
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	IF(@ProfileCreationID=0)
		--insert
		BEGIN
			INSERT INTO [dbo].[ProfileCreationFromEmailRcvSvr](EmailReceiveFromSvcID,IsProfileCreated,CompanyID)  
			VALUES(@EmailReceiveFromSvcID,@IsProfileCreated,@CompanyID) 
			SET  @ID=IDENT_CURRENT('ProfileCreationFromEmailRcvSvr')
		END
		--UPDATe
	ELSE
		BEGIN
			UPDATE  [dbo].[ProfileCreationFromEmailRcvSvr] 
			SET  IsProfileCreated= @IsProfileCreated
				,IsRchilli=@IsRchilli           
			WHERE ProfileCreationID=@ProfileCreationID
	
			IF (@IsProfileCreated=1    	
				AND @EmailReceiveFromSvcID > 0
				AND @EmailReceiveFromSvcID IS NOT NULL
				AND @CandidateID <> 0
				AND @CandidateID IS NOT NULL
				)
				BEGIN
					IF (NOT EXISTS (SELECT 1
						FROM EmailReceiveFromSvcCandidate WITH (NOLOCK)
						WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID
						)
					)
					BEGIN
						INSERT INTO [dbo].EmailReceiveFromSvcCandidate (EmailReceiveFromSvcID,CandidateID,CompanyID)
						VALUES (@EmailReceiveFromSvcID,@CandidateID,@CompanyID)				
					END
				ELSE
					BEGIN
						UPDATE 	[dbo].EmailReceiveFromSvcCandidate
						SET CandidateID=@CandidateID
						WHERE 	EmailReceiveFromSvcID=@EmailReceiveFromSvcID
					END			
			END
			SET  @ID=@ProfileCreationID
		END

	--Move Candidate into assessment and send an email
	IF (Len(@RequirementCode)>0)
		BEGIN
			DECLARE @RequirementID INT=0
			DECLARE @UserID INT=0
			DECLARE @AccountType INT=0
			DECLARE @CandidateIDs VARCHAR(1000) = NULL
			SET @UserID=1560 --as of now used ARTIE user (2381--devlopment user ID)
			SELECT @RequirementID=requirementID,@AccountType=CM.ClientAccountTypeID 
			FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN ClientMaster CM WITH(NOLOCK)
				ON CM.ClientID=RM.ClientID
			WHERE RM.RequirementCode=@RequirementCode
			IF(@RequirementID>0)
				BEGIN
					SET @CandidateIDs=LTRIM(RTRIM(STR(@CandidateID)))					
					EXEC Beta_usp_Assessment_Marketing_Note @RequirementID,@CandidateIDs,@UserID,@AccountType,@CompanyID
				END
			
		END
	
	SELECT  @ID 
     
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
		SELECT 0;
	END CATCH;
END

GO

