
CREATE PROCEDURE [Usp_GetUserClientChecksByCCOA]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 13-Sep-17
	-- Description	: Get All Record by Client Check and Offer accepted
	--Parameters	: Exec [Usp_GetAll_UserClientChecksByClientCheck] 2, 2262
	-- =============================================
	@ClientID INT = 0	
	,@OfferAcceptedID INT = 0
	,@ClientDivisionID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
;with tmp as (
SELECT	cm.ClientName
		,ChkM.Checks
		,ccs.Summary
		,TOC.TOCSummary
		,toc.TypeOfCheck
		,ccs.BackgroundAgency
		,ccs.IsESignAcceptable
		,ccs.IMPComplianceNotes
		,ccs.ClientCheckID
		,CCs.ClientDivisionID
		,CD.DivisionTypeText
		FROM ClientChecks CCs WITH (NOLOCK)
			INNER JOIN CheckMaster ChkM WITH (NOLOCK) on chkm.CheckID=CCs.CheckID
			inner join ClientMaster cm WITH (NOLOCK) on cm.ClientID=CCs.ClientID
			LEFT JOIN TypesOfChecks TOC WITH (NOLOCK)on TOC.ClientCheckID=CCs.ClientCheckID
			Left Join ClientDivision CD WITH (NOLOCK)on CD.ClientDivisionID = CCs.ClientDivisionID			
			
		WHERE cm.ClientID= @ClientID and 
		(((@ClientDivisionID is null or @ClientDivisionID = 0) and 1=1)
		OR
		(@ClientDivisionID is not null and @ClientDivisionID > 0) 
		  AND  (ccs.ClientDivisionID is null or ccs.ClientDivisionID = @ClientDivisionID)) 
		)
		select ccs.ClientName
		,ccs.Checks
		,ccs.Summary
		,ccs.TOCSummary
		,ccs.TypeOfCheck
		,ccs.BackgroundAgency
		,ccs.IsESignAcceptable
		,ccs.IMPComplianceNotes
		,ccs.ClientCheckID
		,IsChecked
		,UserComment
		,UCCs.UserClientCheckID			
		,UCCs.ClientCheckID
		,UCCs.OfferAcceptedID		
		,UCCs.CreatedBy
		,UCCs.CreatedDate
		,UCCs.ModifiedBy
		,UCCs.ModifiedDate	
		,ccs.ClientDivisionID
		,ccs.DivisionTypeText
		 from tmp ccs
			
			LEFT JOIN UserClientChecks UCCs WITH (NOLOCK) on UCCs.ClientCheckID=ccs.ClientCheckID
			and  UCCs.OfferAcceptedID = @OfferAcceptedID

		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

