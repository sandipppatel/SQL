CREATE PROCEDURE [Beta_Usp_IU_CoronaCommunication]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 24-03-2020
-- Description	: Insert or update Corona Communication
-- =============================================
@ClientID varchar(250) = null
,@CommunicationSubject varchar(250) =null
,@CommunicationMessage nvarchar(max) = null
,@IsClientRequest bit = 0
,@EmailReceivedDate datetime = null
,@EmailSentDate datetime = null
,@IsActive bit = 0 
,@CreatedOrModifiedBy INT=0,
@CompanyID TINYINT = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into CoronaCommunication(						
						ClientID
						,CommunicationSubject
						,CommunicationMessage
						,IsClientRequest
						,EmailReceivedDate
						,EmailSentDate
						,IsActive
						,CreatedBy
						,CreatedDate
						,CompanyID						
						)
					Values(
						@ClientID						
						,@CommunicationSubject
						,@CommunicationMessage
						,@IsClientRequest
						,@EmailReceivedDate
						,@EmailSentDate
						,@IsActive
						,@CreatedOrModifiedBy
						,GetDate()
						,@CompanyID)

		SET @ID = IDENT_CURRENT('CoronaCommunication')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

/****** Object:  StoredProcedure [dbo].[Beta_Usp_GetAllCoronaCommunication]    Script Date: 3/26/2020 6:45:34 AM ******/
SET ANSI_NULLS ON

GO

