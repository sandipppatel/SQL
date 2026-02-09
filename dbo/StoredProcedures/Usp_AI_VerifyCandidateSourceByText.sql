CREATE PROCEDURE [Usp_AI_VerifyCandidateSourceByText]
/*
Author		:	Anugrah Shrivastava
Created ON.	:	14-Feb-2023
Description :	get details for cadidatesourceifexist
Change History 
Sr.No         Name                Date                   change                                               Reason
1)     Sunil Jadhav           26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
*/
	@SourceMasterText varchar(200) = NULL,
	@SourceMasterTxnText varchar(200) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		 SELECT  @SourceMasterText    =  UPPER(ISNULL(@SourceMasterTxnText,'---'))
		      ,  @SourceMasterTxnText =  UPPER(ISNULL(@SourceMasterText,'---'))

          SELECT TOP 1 CST.CandidateSourceTxnID
                      ,CST.SourceText as CandidateSourceTxnText
                      ,CSM.CandidateSourceMasterID
                      ,CSM.SourceText as CandidateSourceText
                      ,CSM.IsActive as SourceMasterIsActive
                      ,CST.IsActive as SourceTxnIsActive
            from CandidateSourceTxn CST WITH (NOLOCK)
           INNER JOIN CandidateSourceMaster CSM WITH (NOLOCK) 
				  ON CSM.CandidateSourceMasterID=CST.CandidateSourceMasterID --19: jobportal
		   where CST.SourceText IN( @SourceMasterTxnText , @SourceMasterText)
            --where CST.SourceText = @SourceMasterTxnText OR CSM.SourceText= @SourceMasterText

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

