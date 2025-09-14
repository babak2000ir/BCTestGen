page 70300 "Test Gen Management List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Test Gen Management";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(ID; Rec.ID)
                {
                    ToolTip = 'Specifies the value of the ID field.', Comment = '%';
                    ApplicationArea = All;
                }
                field("Table ID"; Rec."Table ID")
                {
                    ToolTip = 'Specifies the value of the Table ID field.', Comment = '%';
                    ApplicationArea = All;
                }
                field("Table Name"; Rec."Table Name")
                {
                    ToolTip = 'Specifies the value of the Table Name field.', Comment = '%';
                    ApplicationArea = All;
                }
                field("Iteration Count"; Rec."Iteration Count")
                {
                    ToolTip = 'Specifies the value of the Iteration Count field.', Comment = '%';
                    ApplicationArea = All;
                }
                field("Selected Record"; Rec."Selected Record")
                {
                    ToolTip = 'Specifies the value of the Selected Record field.', Comment = '%';
                    ApplicationArea = All;
                }
                field(Result; Rec.Result)
                {
                    ToolTip = 'Specifies the value of the Result field.', Comment = '%';
                    ApplicationArea = All;
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedAt field.', Comment = '%';
                    ApplicationArea = All;
                }
                field(SystemModifiedAt; Rec.SystemModifiedAt)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedAt field.', Comment = '%';
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Generate & Post Orders")
            {

                trigger OnAction()
                var
                    SalesHeader: Record "Sales Header";
                    SalesHeaderNew: Record "Sales Header";
                    SalesLine: Record "Sales Line";
                    SalesLineNew: Record "Sales Line";
                    SalesPost: Codeunit "Sales-Post";
                    Count: Integer;
                    Counter: Integer;
                    CurrentRecord: Record "Test Gen Management";
                begin
                    CurrentRecord := Rec;
                    Count := Rec."Iteration Count";
                    If SalesHeader.Get(SalesHeader."Document Type"::Order, CurrentRecord."Selected Record") then begin
                        for Counter := 1 to Count do begin
                            CurrentRecord.Result := StrSubstNo('%1 from %2', Counter, Count);
                            CurrentRecord.Modify();
                            Commit();

                            SalesHeaderNew.Init();
                            SalesHeaderNew."Document Type" := SalesHeader."Document Type"::Order;
                            SalesHeaderNew."No." := '';
                            SalesHeaderNew.Validate("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                            SalesHeaderNew.Status := SalesHeaderNew.Status::Open;
                            SalesHeaderNew.Insert(true);

                            SalesLine.Reset();
                            SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
                            SalesLine.SetRange("Document No.", SalesHeader."No.");
                            If SalesLine.FindSet() then
                                repeat
                                    SalesLineNew.Init();
                                    SalesLineNew."Document Type" := SalesLineNew."Document Type"::Order;
                                    SalesLineNew."Document No." := SalesHeaderNew."No.";
                                    SalesLineNew."Line No." := SalesLine."Line No.";
                                    SalesLineNew.Insert(true);
                                    SalesLineNew.Validate(Type, SalesLine.Type);
                                    SalesLineNew.Validate("No.", SalesLine."No.");
                                    SalesLineNew.Validate(Quantity, SalesLine.Quantity);
                                    SalesLineNew.Modify(true);
                                until SalesLine.Next() = 0;

                            SalesHeaderNew.PerformManualRelease();
                            Commit();
                            SalesHeaderNew.Ship := true;
                            SalesHeaderNew.Invoice := true;
                            SalesHeaderNew.Modify(true);
                            SalesPost.run(SalesHeaderNew);
                            Commit();
                        end;
                    end;
                end;
            }
        }
    }
}